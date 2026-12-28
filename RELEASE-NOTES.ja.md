## v2.3.2 · Windows x64 / Mac ARM64

Windows 版のリビジョン 15 では、Windows PowerShell 5.1 の `Start-Process` で検証を実行すると終了コード 87 が返る問題を修正しました。`--self-check` と `--verify-package` のどちらもご利用いただけます。修正前の Windows 版をお持ちの方は、ZIP ファイルと検証用の 3 ファイルをまとめてダウンロードし直してください。Mac 版のビルド 14 に変更はありません。

Windows 版と Mac 版を同じリリースにまとめました。Windows 版は英語、日本語、繁体字中国語からお選びください。ZIP ファイルは新しいフォルダーにすべて展開し、ファイル名は変更しないでください。Windows 版は、画面の表示や処理の開始前に同梱の 56 ファイルを検証します。検証に失敗した場合は、公式の ZIP ファイルをもう一度展開してください。

Windows 版では、起動待ち時間の範囲内で、新しく起動したゲームの動作を最長 2 秒間確認します。確認中にゲームが終了した場合や、起動待ちがタイムアウトした場合は、ツールが変更した電源プランと Game DVR の設定を元に戻す処理を行います。起動確認後の異常終了は監視しません。

### Mac · JP · Build 14

起動時に署名付きの一覧とアプリ内のファイルを照合します。検証に失敗した場合は、公式の ZIP ファイルをもう一度展開し、アプリを丸ごと入れ直してください。ゲームと XXMI は検証の対象外です。フレーム時間の記録を有効にすると Yostar ランチャーが起動できないことがある問題も修正しました。 macOS のログで各フレームの表示間隔を取得できない場合、該当する統計値は空欄になります。

Mac では日本版用に Wine の修正を適用したボトルを作成できます。修正済みのボトルも引き続き使えます。フレーム時間とキャッシュの変化を記録する機能を追加しました。通常の CrossOver では 4 通りの単体テストに成功しました。Wine 修正モードでは、超解像機能は外部 MetalFX プレビューのみご利用いただけます。ログイン、マップへの移動、プレイ中のフレームレートは未確認です。

[Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip)

## 2.3.2 · Wine の修正と計測

通常の CrossOver では従来の 4 通りを選べます。ゲームのプロセスが起動しても画面が表示されない場合は「修正を適用して複製」をお試しください。/Applications にインストールした CrossOver 26.3（26.3.0.39832）、macOS 14 以降、Apple 提供の Python 3.9 以降、[DXMT 0.81](https://github.com/3Shain/dxmt/releases/tag/v0.81) が必要です。dxmt-v0.81.tar.gz を展開せずに「ダウンロード」に保存し、元の日本版ボトルと XXMI を選んで、パスの確認後にセットアップしてください。同梱の Wine 11 修正用ファイルとお使いの Mac のファイルから、末尾が -W13 の専用ボトルを作成します。Wine 修正モードの超解像機能は外部 MetalFX プレビューのみです。以下のゲーム内 DLSS の説明は通常の CrossOver をお使いの場合に限ります。

修正済みのボトルをお持ちの場合は、対象のボトルを選んで「修正済みを使用」を選択してください。設定とログイン情報をそのまま使い、ゲームデータもこのボトルに保存されます。元に戻す際は CrossOver と元のボトルを選び直してください。複製時にログイン情報は引き継がれません。

起動前に「フレーム時間とキャッシュの変化を記録」をオンにすると Metal HUD が表示されます。通常の手順で終了した後、「記録を開く」からご確認ください。frames.csv にはゲームのプロセスに対応する Metal の表示間隔を記録します。result.json の game_fps と p99_ms が空の場合は、測定値を取得できていません。preview-*.csv のウィンドウ更新間隔とプレビュー表示間隔はゲームのフレームレートとは別の値です。

同じバージョン、画質、設定で 2 回起動し、前回終了時と今回起動時（previous_exit_to_start）、起動時と終了時（launch_to_exit）を比較してください。Unity の .spcb と DXMT の共有データベースおよび WAL は別々に記録されます。ファイルが残っていても、実際に再利用されたかどうかは判断できません。記録時にキャッシュは変更されませんが、ディスクの読み取り量が増えます。

このツールは Apple M シリーズ搭載の Mac（ARM64）に対応しています。M4 以降のモデルをおすすめします。M4 で単体テストを行いました。ゲーム内の動作は未確認です。

### Windows x64

Windows x64 向け GUI 版の正式リリースです。ZIP ファイルの SHA-256 ハッシュ値が `SHA256SUMS.txt` の記載と一致することを確認してから、新しいフォルダーに展開し、`Optimizer.exe` を起動してください。旧バージョンと復元用ファイルはそのまま保管してください。署名には従来と同じ自己署名証明書を使用しています。Foxo と BAT ツールは別途ダウンロードしてください。

**Foxo v0.7.2** · 日本語から簡体字中国語への画面翻訳 · [Windows x64 ポータブル版](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) · [更新用 EXE](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe)

[English](RELEASE-NOTES.md) · **日本語** · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

**[Discordに参加する](https://discord.gg/vSjsTCJsfH)**

### GeForce RTX をお使いの方へ

ゲームの画質や動きの滑らかさを調整するには、**NVIDIA App** のご利用をおすすめします。「グラフィックス」→「プログラム設定」でゲームを選択し、「ドライバー設定」までスクロールしてください。

- 画面の動きを滑らかにしたい場合は、 **NVIDIA Smooth Motion（AI フレーム補間）** をオンにしてください。
- アップスケーリングの画質は、「DLSS オーバーライド」で **「DLSS 超解像度」** のモードを選んで調整できます。

ご利用いただける機能は、GPU、ドライバーのバージョン、ゲームの対応状況によって異なります。これらの設定に XXMI は必要ありません。

### 初回ガイドとゲームの起動

1. 初めて起動したときは「クイック開始」を選び、「次へ」を 2 回クリックしてから「完了」をクリックしてください。ガイドを進めても設定は変更されません。
2. お使いのクライアントを選択し、「最適化してゲームを起動」をクリックしてください。日本版は Yostar ランチャーから起動し、プレイ中はランチャーを開いたままにしてください。
3. ゲーム内では、まず画質を「最高」に、フレームレートの上限を 120 FPS に設定し、垂直同期をオフにしてお試しください。フレームレートが安定しない場合は、上限を 60 FPS に下げてみてください。

初回ガイドを完了する前に最適化ツールを終了すると、次回起動時にガイドが再び表示されます。完了後も「設定」→「初回ガイド」からいつでもご覧いただけます。

### XXMI ポータブル版

ガイドを完了したら、メイン画面上部の「再検索」と「設定」の間にある「XXMI」をクリックしてください。「解説動画」を選ぶと、Bilibili で[DLSS 5 の解説動画](https://www.bilibili.com/video/BV1831JziE5U/)をご覧いただけます。

管理者権限を使わずに `Optimizer.exe` を起動し、「XXMI を開く」をクリックしてください。初回は、最適化ツールが [XXMI Launcher 2.5.0 ポータブル版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0) をダウンロードし、ZIP ファイルを検証してから展開します。XXMI の起動時に管理者権限を求められた場合は、Windows の画面の指示に従ってください。次回からは同じボタンで直接起動できます。すでに起動している場合は、開いているウィンドウに切り替えてください。

オフラインでセットアップする場合は、「配布ページ」からあらかじめ `XXMI-Launcher-Portable-v2.5.0.zip` をダウンロードしてください。ファイル名を変更せず、ZIP ファイルのまま `Optimizer.exe` と同じフォルダーに保存してください。最適化ツールはこのファイルを優先して使用します。

動画で紹介している Nexus と ReShade は同梱していません。XXMI を起動しただけでは DLSS 5 は有効になりません。

### RAM ディスク

作業の前に、ゲームとランチャーを終了してください。最適化ツールは、RAM ディスクの作成、手動起動、ログオン時の再構築を行う前に、移動済みのキャッシュへのリンクを確認します。移動先を特定できた場合は、元のパスを現在のユーザーの `%TEMP%` 配下にある通常のフォルダーに戻し、旧バージョンの自動修復タスクを無効にします。移動先のファイルはそのまま残ります。バックアップが競合した場合や、リンク先を特定できない場合は、処理を中止します。

旧バージョンで RAM ディスクを作成した場合は、旧バージョンの復元機能で元の状態に戻してから、新しいバージョンで RAM ディスクを作成し直してください。これにより、ログオン時に実行されるスクリプトが更新されます。

### 動作確認

ガイドの表示、オンラインでのダウンロード、オフラインでの展開、ファイルの検証が正常に行われることを確認しました。起動テストには模擬プログラムを使用しました。管理者権限で起動した際の XXMI の画面表示と、実際のゲームでの動作は未確認です。

| パッケージ | Windows x64 / Mac ARM64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip) |
| Mac ARM64 · JP | [Azur-Promilia-JP-v2.3.2-mac-arm64.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) |
