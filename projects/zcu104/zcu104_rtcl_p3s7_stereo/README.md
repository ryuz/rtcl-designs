# ZCU104 用 RTCL-P3S7-MIPI ステレオ高速度カメラ動作サンプル

## 概要

AMD ZCU104 評価ボードで [RTCL-P3S7-MIPI グローバルシャッター高速度カメラ](https://rtc-lab.com/products/rtcl-cam-p3s7-mipi/)を 2 台使用するサンプルです。

Digilent 社の [FMC Pcam Adapter](https://digilent.com/shop/fmc-pcam-adapter/) を取り付け、カメラを CH-B と CH-C に接続します。

カメラモジュールには、オンセミ社の [PYTHON300 センサー](https://www.onsemi.jp/products/sensors/image-sensors/python300)と AMD 社の [Spartan-7 FPGA](https://www.amd.com/ja/products/adaptive-socs-and-fpgas/fpga/spartan-7.html) が搭載されています。MIPI D-PHY の物理層を利用し、CSI-2 ではない独自プロトコルで画像を転送します。

カメラ側の Spartan-7 には、[RTCL-P3S7-MIPI のデザイン](../../rtcl_p3s7_mipi/rtcl_p3s7_mipi/)が書き込まれていることを前提とします。ZCU104 側の PL 用 SystemVerilog 設計と、画像を取得・表示する PS 用 Rust アプリを含みます。

## 環境構築

### 機材と接続

- ZCU104 評価ボード
- Digilent FMC Pcam Adapter と MIPI ケーブル 2 本
- RTCL-P3S7-MIPI カメラモジュール 2 台
- 画像表示用ディスプレイ、または X11 転送を利用できる PC

[constrain/top.xdc](./constrain/top.xdc) は CH-B と CH-C のピン割り当てを有効にしています。[app/rust/src/main.rs](./app/rust/src/main.rs) は、2 台をそれぞれ次の I2C デバイスで初期化します。

| カメラ | 接続先 | I2C デバイス | 表示ウィンドウ |
|---|---|---|---|
| 0 | CH-B | `/dev/i2c-11` | `img` |
| 1 | CH-C | `/dev/i2c-12` | `img1` |

I2C のデバイス番号は Linux の構成によって変わる場合があります。接続先と対応する `/dev/i2c-*` を確認してください。

### ZCU104 環境

ZCU104 上に Linux とネットワーク、X11 の表示環境を準備してください。デバイスツリーオーバーレイの適用に加え、`generic-uio`、`u-dma-buf`、I2C マルチプレクサーを利用できるカーネル環境が必要です。[app/zcu104_rtcl_p3s7_stereo.dts](./app/zcu104_rtcl_p3s7_stereo.dts) には、UIO、DMA バッファー、I2C マルチプレクサーの設定があります。ベースのデバイスツリーも、このオーバーレイの参照先に対応している必要があります。

ボード上で Rust アプリをビルドする場合は、例えば Ubuntu 系環境で次のパッケージを用意します。

```bash
sudo apt update
sudo apt install -y build-essential pkg-config libssl-dev libopencv-dev
sudo apt install -y llvm-dev clang libclang-dev xauth x11-apps
```

Rust もインストールしてください。

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source "$HOME/.cargo/env"
rustup default stable
```

[app/rust/.cargo/config.toml](./app/rust/.cargo/config.toml) では `aarch64-unknown-linux-gnu` と `aarch64-linux-gnu-gcc` が指定されています。ボード上でもこのリンカー名が利用できるようにするか、環境に合わせて設定してください。

FPGA デザインのロードには、[jelly-fpga-server](https://github.com/ryuz/jelly-fpga-server) と [jelly-fpga-loader](https://github.com/ryuz/jelly-fpga-loader) を利用できます。サーバーは ZCU104 側で起動し、ローダーは後述の `make` を実行する側に用意します。デバイスファイルのアクセス権も必要です。

### PC 環境

FPGA デザインのビルドには Vivado 2024.2 を使用します。PC から Rust アプリをクロスコンパイルする場合は、Rust、Docker と [cross](https://github.com/cross-rs/cross) を用意してください。

```bash
cargo install cross --git https://github.com/cross-rs/cross
```

リモート実行には PC から ZCU104 への SSH 接続と X11 転送、PC 側の jelly-fpga-loader も必要です。

## 本プロジェクトの使い方

### git リポジトリ取得

```bash
git clone https://github.com/ryuz/rtcl-designs.git --recurse-submodules
cd rtcl-designs
```

### PC 側の Vivado で bit ファイルを作る

#### Tcl ビルド（推奨）

Vivado のコマンドを使用できるようにします。インストール先は環境に合わせてください。

```bash
source /tools/Xilinx/Vivado/2024.2/settings64.sh
```

リポジトリのルートから、次のようにビルドして `app` にコピーします。

```bash
cd projects/zcu104/zcu104_rtcl_p3s7_stereo/syn/tcl
make
make bit_cp
```

生成されるビットストリームは `zcu104_rtcl_p3s7_stereo_tcl.runs/impl_1/zcu104_rtcl_p3s7_stereo.bit` です。`make bit_cp` で `app/zcu104_rtcl_p3s7_stereo.bit` にコピーされます。

#### GUI 版

[syn/vivado2024.2/zcu104_rtcl_p3s7_stereo.xpr](./syn/vivado2024.2/zcu104_rtcl_p3s7_stereo.xpr) を Vivado で開きます。Block Design の再生成が必要な場合は、既存の `design_1` を削除してから、同じディレクトリの `design_1.tcl` を実行してください。その後、合成・インプリメンテーションとビットストリーム生成を行います。

生成した `zcu104_rtcl_p3s7_stereo.bit` は `app` ディレクトリにコピーしてください。

### ZCU104 で PS ソフトをセルフコンパイルして実行

ZCU104 側にもリポジトリをサブモジュール付きで取得し、PC で作成した `zcu104_rtcl_p3s7_stereo.bit` を `projects/zcu104/zcu104_rtcl_p3s7_stereo/app` に配置します。

SSH 経由で表示する場合は、PC 側で X サーバーを起動し、X11 転送を有効にして接続してください。

#### Rust 版の実行

ZCU104 上で jelly-fpga-server を起動したうえで、次のように実行します。

```bash
cd projects/zcu104/zcu104_rtcl_p3s7_stereo/app/rust
make run
```

`make run` は親ディレクトリでデバイスツリーオーバーレイとビットストリームの変換を行い、jelly-fpga-loader でロードした後、Rust アプリを実行します。変換が必要な場合は `dtc` と `bootgen` が必要です。これらを ZCU104 側で使えない場合は、PC 側で `app` ディレクトリの `make` を実行し、生成した `.dtbo` と `.bit.bin` もビットストリームとともにコピーしてください。

ロード先はデフォルトで `127.0.0.1:8051` です。必要に応じて `ZCU104_SERVER_ADDRESS` を指定します。

```bash
make run ZCU104_SERVER_ADDRESS="127.0.0.1:8051" RUN_OPT="--width 320 --height 320 --fps 1000"
```

`RUN_OPT` で画像サイズ、初期 FPS、録画フレーム数を指定できます。デフォルトは 640 × 480、60 FPS、100 フレームです。幅は 1～672、高さは 1～512 を指定でき、それぞれ 16 ピクセル単位、2 ピクセル単位に切り上げられます。FPS は 10～1000 です。設定可能な FPS でも、画像サイズやカメラの状態により実際に達成できない場合があります。

```bash
make run RUN_OPT="--width 320 --height 240 --fps 500 --rec-frames 200"
```

CH-B の画像が `img`、CH-C の画像が `img1` にモノクロで表示されます。`img` ウィンドウの `fps`、`exposure`、`sgain` で両カメラの撮影周期、露光、センサーゲインを調整できます。`dgain` は表示のみに適用されます。

| キー | 操作 |
|---|---|
| `d` | 最新のステレオペアを `dump_0.png`、`dump_1.png` に保存（上書き） |
| `r` | `--rec-frames` で指定したフレーム数を連続取得し、`record/<日時>/img0000_0.png`、`img0000_1.png` などに保存 |
| `q`、Esc | 終了（Ctrl+C でも終了） |

キーボード操作は画像ウィンドウにフォーカスを合わせて行います。録画は動画ファイルではなく連番 PNG です。ファイル名の `_0` は CH-B、`_1` は CH-C に対応します。両画像は同じ DMA フレームから分離し、10 ビット画素値を 16 ビット PNG の上位ビットに格納します。デジタルゲインは保存画像に適用されません。録画フレーム数は 1～16384 で、かつ DMA バッファー容量 ÷ (幅 × 高さ × 4 バイト) 以下にしてください。容量を超える指定では録画せず、エラーを表示してプレビューを続けます。

> **電源について:** 現行の Rust アプリは両カメラの初期化時にセンサーの PGOOD 監視を無効にします。電源の仕様と接続を確認し、動作中の電源切断を避けてください。

### PC で PS ソフトをクロスコンパイルして実行

PC 上で Vivado の bit ファイルを `app` に配置し、`dtc` と `bootgen` を使用できるようにします。`cross` が使用するイメージは [app/rust/Cross.toml](./app/rust/Cross.toml) に指定されています。ターゲット側の Linux と OpenCV の実行環境に合うことも確認してください。

ZCU104 で jelly-fpga-server を起動し、PC から SSH とサーバーの両方に接続できる状態で、次のように実行します。

```bash
cd projects/zcu104/zcu104_rtcl_p3s7_stereo/app/rust
make remote_run \
    ZCU104_SERVER_ADDRESS="192.168.1.100:8051" \
    ZCU104_SSH_ADDRESS="zcu104" \
    RUN_OPT="--width 320 --height 320 --fps 1000"
```

アドレスは環境に合わせて変更してください。`make remote_run` はクロスコンパイル、FPGA デザインのロード、実行ファイルの `/tmp/` への転送、SSH 経由の起動を行います。

### 画像データと同期

PL は両カメラに共通のトリガーを出力し、それぞれの受信 FIFO の後で映像ストリームの同期を行います。同期器には待ち時間とタイムアウトがあるため、両画像の対応はカメラの状態や受信状況にも依存します。

DMA バッファーの 1 画素は 32 ビットで、CH-B の 10 ビット画素が `[9:0]`、CH-C の 10 ビット画素が `[19:10]` に格納されます。フレーム先頭画素の `[27:20]` には CH-B のヘッダー情報が入ります。Rust アプリは両画素を分離し、それぞれ 16 ビットに左詰めして表示・保存します。

## 参考情報

- [RTCL-P3S7-MIPI プロダクトページ](https://rtc-lab.com/products/rtcl-cam-p3s7-mipi/)
- [PYTHON300 データシート](https://www.onsemi.jp/products/sensors/image-sensors/python300)
- [カメラモジュール基板設計](https://github.com/ryuz/rtcl-p3s7-mipi-pcb)
- [AMD ZCU104 評価ボード](https://www.amd.com/en/products/adaptive-socs-and-fpgas/evaluation-boards/zcu104.html)
- [Digilent FMC Pcam Adapter](https://digilent.com/shop/fmc-pcam-adapter/)
