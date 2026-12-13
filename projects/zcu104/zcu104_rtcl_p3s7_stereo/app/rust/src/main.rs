use std::error::Error;
use clap::Parser;

use opencv::*;
use opencv::core::*;

use jelly_lib::linux_i2c::LinuxI2c;
use jelly_mem_access::*;

use rtcl_lib::rtcl_p3s7_module_driver::*;

// use rtcl_p3s7_shared::camera_driver::*;
use rtcl_p3s7_shared::capture_driver::*;
use rtcl_p3s7_shared::timing_generator_driver::TimingGeneratorDriver;

const SYSREG_ID: usize = 0x0000;
const SYSREG_DPHY_SW_RESET: usize = 0x0001;
const SYSREG_CAM_ENABLE: usize = 0x0002;
const SYSREG_CSI_DATA_TYPE: usize = 0x0003;
const SYSREG_DPHY_INIT_DONE: usize = 0x0004;
const SYSREG_FPS_COUNT: usize = 0x0006;
const SYSREG_FRAME_COUNT: usize = 0x0007;
const SYSREG_IMAGE_WIDTH: usize = 0x0008;
const SYSREG_IMAGE_HEIGHT: usize = 0x0009;
const SYSREG_BLACK_WIDTH: usize = 0x000a;
const SYSREG_BLACK_HEIGHT: usize = 0x000b;

// Video format regularizer
const REG_VIDEO_FMTREG_CORE_ID: usize = 0x00;
const REG_VIDEO_FMTREG_CORE_VERSION: usize = 0x01;
const REG_VIDEO_FMTREG_CTL_CONTROL: usize = 0x04;
const REG_VIDEO_FMTREG_CTL_STATUS: usize = 0x05;
const REG_VIDEO_FMTREG_CTL_INDEX: usize = 0x07;
const REG_VIDEO_FMTREG_CTL_SKIP: usize = 0x08;
const REG_VIDEO_FMTREG_CTL_FRM_TIMER_EN: usize = 0x0a;
const REG_VIDEO_FMTREG_CTL_FRM_TIMEOUT: usize = 0x0b;
const REG_VIDEO_FMTREG_PARAM_WIDTH: usize = 0x10;
const REG_VIDEO_FMTREG_PARAM_HEIGHT: usize = 0x11;
const REG_VIDEO_FMTREG_PARAM_FILL: usize = 0x12;
const REG_VIDEO_FMTREG_PARAM_TIMEOUT: usize = 0x13;

#[derive(Parser, Debug)]
#[command(version, about, long_about = None)]
struct Args {
    /// Image width in pixels
    #[arg(short = 'W', long, default_value_t = 640)]
    width: usize,

    /// Image height in pixels
    #[arg(short = 'H', long, default_value_t = 480)]
    height: usize,

    #[arg(short = 'f', long, default_value_t = 60)]
    fps: i32,

    #[arg(short = 'r', long, default_value_t = 100)]
    rec_frames: usize,

    /// Enable color mode (default: monochrome)
    #[arg(short = 'c', long, default_value_t = false)]
    color: bool,

    /// Master Mode (No External Triggers)
    #[arg(short = 'm', long, default_value_t = false)]
    master : bool,

    /// Trigger Mode (External Triggers)
    #[arg(short = 't', long, default_value_t = true)]
    trigger : bool,

    /// PMOD の動作モード (default: 0)
    #[arg(long="pmod-mode", default_value_t = 0)]
    pmod_mode: u16,

    /// Enable color mode (default: monochrome)
    #[arg(long="pgood-off", default_value_t = false)]
    pgood_off: bool,
}

fn main() -> Result<(), Box<dyn Error>> {
    let args = Args::parse();

    let width = (args.width + 15) & !0xf;  // 16ピクセル境界に合わせる
    let height = (args.height + 1) & !0x01;  // 2ピクセル境界に合わせる
    let color = args.color;
    let fps = args.fps;
    let trigger_mode = args.trigger;

    println!("start kv260_rtcl_p3s7_hs");
    println!("Configuration:");
    println!("  width:  {}", width);
    println!("  height: {}", height);
    println!("  color:  {}", color);
    println!("  fps:    {}", fps);
    println!("  trigger mode: {}", trigger_mode);

    // Ctrl+C の設定
    let running = std::sync::Arc::new(std::sync::atomic::AtomicBool::new(true));
    let r = running.clone();
    ctrlc::set_handler(move || {
        r.store(false, std::sync::atomic::Ordering::SeqCst);
    })?;

    // mmap udmabuf
    let udmabuf_device_name = "udmabuf-jelly-vram0";
    println!("\nudmabuf open");
    let udmabuf_acc =
        UdmabufAccessor::<usize>::new(udmabuf_device_name, false).expect("Failed to open udmabuf");
    println!(
        "{} phys addr : 0x{:x}",
        udmabuf_device_name,
        udmabuf_acc.phys_addr()
    );
    println!(
        "{} size      : 0x{:x}",
        udmabuf_device_name,
        udmabuf_acc.size()
    );

    // UIO
    println!("\nuio open");
    let uio_acc = UioAccessor::<usize>::new_with_name("uio_pl_peri").expect("Failed to open uio");
    println!("uio_pl_peri phys addr : 0x{:x}", uio_acc.phys_addr());
    println!("uio_pl_peri size      : 0x{:x}", uio_acc.size());

    let reg_sys = uio_acc.subclone(0x00000000, 0x400);
    let reg_timgen = uio_acc.subclone(0x00010000, 0x400);
    let reg_fmtr = uio_acc.subclone(0x00100000, 0x400);
    let reg_wdma_img = uio_acc.subclone(0x00210000, 0x400);
//  let reg_wdma_blk = uio_acc.subclone(0x00220000, 0x400);

    println!("CORE ID");
    println!("reg_sys      : {:08x}", unsafe { reg_sys.read_reg(0) });
    println!("reg_timgen   : {:08x}", unsafe { reg_timgen.read_reg(0) });
    println!("reg_fmtr     : {:08x}", unsafe { reg_fmtr.read_reg(0) });
    println!("reg_wdma_img : {:08x}", unsafe { reg_wdma_img.read_reg(0) });

//  let i2c = LinuxI2c::new("/dev/i2c-11", 0x10)?;  // CH-B
//  let i2c = LinuxI2c::new("/dev/i2c-12", 0x10)?;  // CH-C
    let i2c_0 = LinuxI2c::new("/dev/i2c-11", 0x10)?;
    let i2c_1 = LinuxI2c::new("/dev/i2c-12", 0x10)?;
    let mut cam = [RtclP3s7ModuleDriver::new(i2c_0), RtclP3s7ModuleDriver::new(i2c_1)];

    for i in 0..2 {
        println!("camera[{}] module id      : {:04x}", i, cam[i].module_id()?);
        println!("camera[{}] module version : {:04x}", i, cam[i].module_version()?);
        println!("camera[{}] sensor id      : {:04x}", i, cam[i].sensor_id()?);

        /*
        cam.set_sensor_pgood_enable(false);
        cam.set_color(color);
        cam.set_black_lines(15)?;
        cam.set_image_size(width, height)?;
        cam.set_slave_mode(trigger_mode)?;
        cam.set_trigger_mode(trigger_mode)?;
        */

        // MMCM 設定
        cam[i].set_dphy_speed(1250000000.0)?;

        // カメラ基板初期化
        cam[i].set_sensor_pgood_enable(false)?;
        cam[i].set_sensor_power_enable(false)?;
        cam[i].set_dphy_reset(true)?;
        std::thread::sleep(std::time::Duration::from_millis(10));

        // モード設定
        cam[i].set_camera_mode(CameraMode::HighSpeed)?;
    //  cam[i].set_camera_mode(CameraMode::Csi2)?;

        // CSI2の場合
    //  cam_i2c.set_csi2_word_count((width * 10 / 8) as u16)?;

        // センサー電源ON
        cam[i].set_sensor_power_enable(true)?;
        std::thread::sleep(std::time::Duration::from_millis(10));

        // センサー基板 DPHY-TX リセット解除
        cam[i].set_dphy_reset(false)?;
        if !cam[i].dphy_init_done()? {
            return Err("CAM DPHY TX init_done = 0".into());
        }
            
        // xsm_delay
        let xsm_delay = cam[i].calc_xsm_delay(width);
        cam[i].set_xsm_delay(xsm_delay)?;
        cam[i].set_nzrot_xsm_delay_enable(true)?;
        cam[i].set_zero_rot_enable(true)?;

        // センサー起動
        cam[i].set_color(false)?;
        cam[i].set_sensor_enable(true)?;

        // ROI 設定
        cam[i].set_roi0(width as u16, height as u16, None, None)?;
        cam[i].set_gain_db(0.0)?;
        cam[i].set_mult_timer0(72)?;  // 68MHz
        cam[i].set_fr_length0(0)?;
        cam[i].set_exposure0(10000)?;
        std::thread::sleep(std::time::Duration::from_micros(1000));

        // スレーブモード、トリガーモード設定
        cam[i].set_slave_mode(trigger_mode)?;
        cam[i].set_triggered_mode(trigger_mode)?;
    }

    unsafe {
        reg_sys.write_reg(SYSREG_IMAGE_WIDTH, width);
        reg_sys.write_reg(SYSREG_IMAGE_HEIGHT, height);
        reg_sys.write_reg(SYSREG_BLACK_WIDTH, 1280);
        reg_sys.write_reg(SYSREG_BLACK_HEIGHT, cam[0].black_lines() as usize);
    }

    // 動作開始
    cam[0].set_sequencer_enable(true)?;
    cam[1].set_sequencer_enable(true)?;

    // video input start
    std::thread::sleep(std::time::Duration::from_micros(1000));
    unsafe {
        reg_fmtr.write_reg(REG_VIDEO_FMTREG_CTL_FRM_TIMER_EN, 1);
        reg_fmtr.write_reg(REG_VIDEO_FMTREG_CTL_FRM_TIMEOUT, 20000000);
        reg_fmtr.write_reg(REG_VIDEO_FMTREG_PARAM_WIDTH, width);
        reg_fmtr.write_reg(REG_VIDEO_FMTREG_PARAM_HEIGHT, height);
        reg_fmtr.write_reg(REG_VIDEO_FMTREG_PARAM_FILL, 0x0);
        reg_fmtr.write_reg(REG_VIDEO_FMTREG_PARAM_TIMEOUT, 100000);
        reg_fmtr.write_reg(REG_VIDEO_FMTREG_CTL_CONTROL, 0x03);
    }
    std::thread::sleep(std::time::Duration::from_micros(1000));

    let mut video_capture = CaptureDriver::new_with_size(reg_wdma_img, udmabuf_acc.clone(), 4, 4)?;

    let mut timgen = TimingGeneratorDriver::new(reg_timgen);

    // ウィンドウ作成
    highgui::named_window("img", highgui::WINDOW_AUTOSIZE)?;
    highgui::resize_window("img", width as i32 + 128, height as i32 + 256)?;
    let mut view0 = Mat::new_rows_cols_with_default(height as i32, width as i32, CV_8UC1, Scalar::all(0.0))?;
    let mut view1 = Mat::new_rows_cols_with_default(height as i32, width as i32, CV_8UC1, Scalar::all(0.0))?;

    // トラックバー生成
    create_cv_trackbar("sgain",      0,  200,  10)?;    // センサーゲイン
    create_cv_trackbar("dgain",      0,  200,  10)?;    // デジタルゲイン
    create_cv_trackbar("fps",       10, 1000, fps)?;
    create_cv_trackbar("exposure",  10, 1000, 950)?;

    // 画像表示ループ
    while running.load(std::sync::atomic::Ordering::SeqCst) {
        // ESC キーで終了
        let key = highgui::wait_key(10).unwrap();
        if key == 0x1b {
            break;
        }

        // トラックバー値取得
        let sgain_db = (get_cv_trackbar_pos("sgain")? as f32 - 10.0) / 10.0;
        let dgain_db = (get_cv_trackbar_pos("dgain")? as f32 - 10.0) / 10.0;
        let fps = get_cv_trackbar_pos("fps")? as f32;
        let exposure = get_cv_trackbar_pos("exposure")? as u16;

        // us 単位に変換
        let period_us = 1000000.0 / fps;
        let exposure_us = period_us * (exposure as f32 / 1000.0);
        if trigger_mode {
            timgen.set_timing(period_us, exposure_us)?;
        }
        // else {
        //     cam.set_frame_period(period_us)?;
        //     cam.set_exposure(exposure_us)?;
        // }

        // CaptureDriver で 1frame キャプチャ
        video_capture.record(width, height, 1)?;
        let img = video_capture.read_image_mat_u32(0)?;

        for ((&pixel, pixel0), pixel1) in img.data_typed::<i32>()?
            .iter()
            .zip(view0.data_typed_mut::<u8>()?.iter_mut())
            .zip(view1.data_typed_mut::<u8>()?.iter_mut())
        {
            (*pixel0, *pixel1) = stereo_pixel_to_u8(pixel);
        }
        highgui::imshow("img", &view0)?;
        highgui::imshow("img1", &view1)?;
    }

    println!("Exiting video capture loop.");

    // // ウィンドウ作成
    // highgui::named_window("img", highgui::WINDOW_AUTOSIZE)?;
    // highgui::resize_window("img", width as i32 + 128, height as i32 + 256)?;
    // highgui::wait_key(0)?;
    // return Ok(());


    /*
    let mut timgen = TimingGeneratorDriver::new(reg_timgen);

    let i2c = LinuxI2c::new("/dev/i2c-10", 0x10)?;
    let mut cam = CameraDriver::new(i2c, reg_sys, reg_fmtr);

    if args.pgood_off {
        cam.set_sensor_pgood_enable(false);
    }

    cam.set_color(color);
    cam.set_black_lines(15)?;
    cam.set_image_size(width, height)?;
    cam.set_slave_mode(trigger_mode)?;
    cam.set_trigger_mode(trigger_mode)?;
    if let Err(err) = cam.open() {
        if err.to_string().contains("Sensor power good signal indicates failure") {
            println!("\n!! sensor power good error. !! Retry with --pgood-off option.");
            return Ok(());
        } else {
            return Err(err);
        }
    }

    // PMODモード設定
    cam.set_pmod_mode(args.pmod_mode)?;

    cam.set_monitor_select(2)?;

    std::thread::sleep(std::time::Duration::from_millis(1000));

    println!("camera module id      : {:04x}", cam.module_id()?);
    println!("camera module version : {:04x}", cam.module_version()?);
    println!("camera sensor id      : {:04x}", cam.sensor_id()?);
    let mut video_capture = CaptureDriver::new(reg_wdma_img, udmabuf_acc.clone())?;

    // ウィンドウ作成
    highgui::named_window("img", highgui::WINDOW_AUTOSIZE)?;
    highgui::resize_window("img", width as i32 + 128, height as i32 + 256)?;

    // トラックバー生成
    create_cv_trackbar("sgain",      0,  200,  10)?;    // センサーゲイン
    create_cv_trackbar("dgain",      0,  200,  10)?;    // デジタルゲイン
    create_cv_trackbar("fps",       10, 1000, fps)?;
    create_cv_trackbar("exposure",  10, 1000, 950)?;
    create_cv_trackbar("xsm_delay",  0,  255,   0)?;
    
    // 画像表示ループ
    while running.load(std::sync::atomic::Ordering::SeqCst) {
        // ESC キーで終了
        let key = highgui::wait_key(10).unwrap();
        if key == 0x1b {
            break;
        }

        // トラックバー値取得
        let sgain_db = (get_cv_trackbar_pos("sgain")? as f32 - 10.0) / 10.0;
        let dgain_db = (get_cv_trackbar_pos("dgain")? as f32 - 10.0) / 10.0;
        let fps = get_cv_trackbar_pos("fps")? as f32;
        let exposure = get_cv_trackbar_pos("exposure")? as u16;

        let xsm_delay = get_cv_trackbar_pos("xsm_delay")? as u16;
        cam.set_xsm_delay(xsm_delay)?;

        // us 単位に変換
        let period_us = 1000000.0 / fps;
        let exposure_us = period_us * (exposure as f32 / 1000.0);
        if trigger_mode {
            timgen.set_timing(period_us, exposure_us)?;
        }
        else {
            cam.set_frame_period(period_us)?;
            cam.set_exposure(exposure_us)?;
        }
        
        // CaptureDriver で 1frame キャプチャ
        video_capture.record(width, height, 1)?;
        let mut img = video_capture.read_image_mat(0)?;

        // センサーゲインを適用
        cam.set_gain(sgain_db)?;

        // センサーゲインの代わりにデジタルゲインを適用
        let dgain_scale = 10.0_f64.powf(dgain_db as f64 / 20.0);
        let mut img_dgain = Mat::default();
        img.convert_to(&mut img_dgain, -1, dgain_scale, 0.0)?;
        img = img_dgain;

        // 10bit 画像なので加工して表示
        let mut view = Mat::default();
        img.convert_to(&mut view, CV_16U, 64.0, 0.0)?;

        if color {
            let mut view_rgb = Mat::default();
            imgproc::cvt_color(&view, &mut view_rgb, imgproc::COLOR_BayerBG2BGR, 0)?;
            highgui::imshow("img", &view_rgb)?;
        } else {
            highgui::imshow("img", &view)?;
        }

        // キーボード操作
        let ch = key as u8 as char;
        match ch {
            'q' => { break; },
            'p' => {
                println!("camera module id      : {:04x}", cam.module_id()?);
                println!("camera module version : {:04x}", cam.module_version()?);
                println!("camera sensor id      : {:04x}", cam.sensor_id()?);
                println!("sensor_ready : {}", cam.sensor_ready()?);
                println!("sensor_pgood : {}", cam.sensor_pgood()?);
                println!("fr_length    : {}", cam.fr_length());
                println!("fps : {:8.3} ({:8.3} ns)", cam.measure_fps(), cam.measure_frame_period());
            },
            'x' => {
                println!("---- sensor reg ----");
                cam.print_sensor_register();
                println!("------ end  ------");
            },
            'z' => {
                cam.print_timing_status();
            }
            'd' => {
                println!("write : dump.png");
                imgcodecs::imwrite("dump.png", &view, &Vector::<i32>::new())?;
            },
            'r' => {  // 動画記録
                // 日時のディレクトリを生成
                let now = chrono::Local::now();
                let _ = std::fs::create_dir("record");
                let dir_name = format!("record/{}", now.format("%Y%m%d-%H%M%S"));
                std::fs::create_dir(&dir_name).expect("Failed to create directory");
                println!("record to {}", dir_name);
                
                // 100フレーム録画
                let frames = args.rec_frames;
                video_capture.record(width, height, frames)?;
                for f in 0..frames {
                   let img = video_capture.read_image_mat(f)?;
                    let mut view = Mat::default();
                    img.convert_to(&mut view, CV_16U, 64.0, 0.0)?;
                    let file_name = format!("{}/img{:04}.png", dir_name, f);
                    imgcodecs::imwrite(&file_name, &view, &Vector::<i32>::new())?;
                }
                println!("record done");
            },
            _ => {
            }
        }
    }
    
    cam.close()?;

    println!("done");

    return Ok(());
    */

    Ok(())
}


fn stereo_pixel_to_u8(pixel: i32) -> (u8, u8) {
    let pixel = pixel as u32;
    (((pixel & 0x3ff) >> 2) as u8, (((pixel >> 10) & 0x3ff) >> 2) as u8)
}

#[cfg(test)]
mod tests {
    use super::stereo_pixel_to_u8;

    #[test]
    fn separates_stereo_pixels_and_ignores_header_bits() {
        assert_eq!(stereo_pixel_to_u8(0), (0, 0));
        assert_eq!(stereo_pixel_to_u8((0x3ff << 10) | 4), (1, 255));
        assert_eq!(stereo_pixel_to_u8((0xfff0_0000u32 | (8 << 10) | 0x3ff) as i32), (255, 2));
    }
}

fn create_cv_trackbar(trackbarname: &str, minval: i32, maxval: i32, inival: i32) -> opencv::Result<()> {
    let winname = "img";
    highgui::create_trackbar(trackbarname, &winname, None, maxval, None)?;
    highgui::set_trackbar_min(trackbarname, &winname, minval)?;
    highgui::set_trackbar_max(trackbarname, &winname, maxval)?;
    highgui::set_trackbar_pos(trackbarname, &winname, inival)?;
    Ok(())
}

fn get_cv_trackbar_pos(trackbarname: &str) -> opencv::Result<i32> {
    let winname = "img";
    let val = highgui::get_trackbar_pos(trackbarname, &winname)?;
    Ok(val)
}
