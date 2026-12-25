## v2.3.1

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

| パッケージ | Windows x64 |
| --- | --- |
| en | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-en.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-en.zip) |
| ja | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-ja.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-ja.zip) |
| zh-TW | [AzurPromilia-PC-Optimizer-GUI-v2.3.1-zh-TW.zip](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.1/AzurPromilia-PC-Optimizer-GUI-v2.3.1-zh-TW.zip) |
