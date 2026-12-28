<div align="center">

<img src="docs/assets/project-logo.png" width="144" height="144" alt="Azur Promilia Optimizer" />

<a href="https://discord.gg/vSjsTCJsfH"><img src="https://img.shields.io/badge/Discord%20%E3%81%AB%E5%8F%82%E5%8A%A0-5865F2?style=for-the-badge&amp;logo=discord&amp;logoColor=white" alt="Discord に参加" /></a>

# Azur Promilia PC 最適化ツール（日本版・韓国版・台湾版対応）

Windows でゲームの起動設定を調整し、シェーダーキャッシュを管理できます。カクつきが気になるときは、CPU、メモリ、GPU の使用状況を記録して原因を調べられます。

<a href="https://github.com/ExpGiftia/azur-promilia-optimizer/releases/latest">Windows 版 v2.3.2 をダウンロード</a> · <a href="docs/MAC-v2.3.2.ja.md">Mac 版 v2.3.2 のご案内</a> · <a href="#クイックスタート">クイックスタート</a> · <a href="#バージョン履歴">バージョン履歴</a>

<a href="./README.zh-CN.md" lang="zh-CN">简体中文</a> · <a href="./README.zh-TW.md" lang="zh-TW">繁體中文</a> · <a href="./README.md" lang="en">English</a> · <strong>日本語</strong>

<a href="./LICENSE-PolyForm-Noncommercial-1.0.0.md">コード · PolyForm Noncommercial 1.0.0</a> &nbsp;|&nbsp; <a href="./LICENSE">ドキュメント · CC BY-SA 4.0</a>

</div>

## [Windows x64 v2.3.2 · 正式版](./RELEASE-NOTES.ja.md) · [GitHub](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/SHA256SUMS.txt)

[English ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-en.zip) · [日本語 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-ja.zip) · [繁體中文 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/AzurPromilia-PC-Optimizer-GUI-v2.3.2-zh-TW.zip)

Foxo 単体 v0.7.2 · [ポータブル版](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) · [更新用 EXE](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe)

ZIP ファイルの中身をすべて書き込み可能なフォルダーに展開し、`Optimizer.exe` を起動してください。Windows 用の ZIP ファイルには GUI 版が含まれています。Foxo と BAT 版は別途ダウンロードしてください。

### GeForce RTX をお使いの方へ

ゲームの画質や動きの滑らかさを調整するには、**NVIDIA App** のご利用をおすすめします。「グラフィックス」→「プログラム設定」でゲームを選択し、「ドライバー設定」までスクロールしてください。

- 画面の動きを滑らかにしたい場合は、 **NVIDIA Smooth Motion（AI フレーム補間）** をオンにしてください。
- アップスケーリングの画質は、「DLSS オーバーライド」で **「DLSS 超解像度」** のモードを選んで調整できます。

ご利用いただける機能は、GPU、ドライバーのバージョン、ゲームの対応状況によって異なります。これらの設定に XXMI は必要ありません。

## クイックスタート

RAM ディスクは任意の機能です。ご利用になる場合は、先に[設定手順と注意事項](RELEASE-NOTES.ja.md)をご覧ください。

1. 初めて起動したときは「クイック開始」を選び、「次へ」を 2 回クリックしてから「完了」をクリックしてください。ガイドを進めても設定は変更されません。
2. お使いのクライアントを選択し、「最適化してゲームを起動」をクリックしてください。日本版は Yostar ランチャーから起動し、プレイ中はランチャーを開いたままにしてください。
3. ゲーム内では、まず画質を「最高」に、フレームレートの上限を 120 FPS に設定し、垂直同期をオフにしてお試しください。フレームレートが安定しない場合は、上限を 60 FPS に下げてみてください。

初回ガイドを完了する前に最適化ツールを終了すると、次回起動時にガイドが再び表示されます。完了後も「設定」→「初回ガイド」からいつでもご覧いただけます。

**詳しい手順をご覧になりたい方へ**

ガイドの選択画面で「詳細設定」を選ぶと、画質の調整、キャッシュの移動、RAM ディスクの設定、パフォーマンスの記録、復元の手順をご覧いただけます。確認画面では、最初に「戻る」が選択されています。「続行」をクリックし、3 秒後に「よろしいですか？」をクリックしてください。さらに 3 秒待ってから「本当ですか？」をクリックすると、ガイドが始まります。

### XXMI ポータブル版

ガイドを完了したら、メイン画面上部の「再検索」と「設定」の間にある「XXMI」をクリックしてください。「解説動画」を選ぶと、Bilibili で[DLSS 5 の解説動画](https://www.bilibili.com/video/BV1831JziE5U/)をご覧いただけます。

管理者権限を使わずに `Optimizer.exe` を起動し、「XXMI を開く」をクリックしてください。初回は、最適化ツールが [XXMI Launcher 2.5.0 ポータブル版](https://github.com/SpectrumQT/XXMI-Launcher/releases/tag/v2.5.0) をダウンロードし、ZIP ファイルを検証してから展開します。XXMI の起動時に管理者権限を求められた場合は、Windows の画面の指示に従ってください。次回からは同じボタンで直接起動できます。すでに起動している場合は、開いているウィンドウに切り替えてください。

オフラインでセットアップする場合は、「配布ページ」からあらかじめ `XXMI-Launcher-Portable-v2.5.0.zip` をダウンロードしてください。ファイル名を変更せず、ZIP ファイルのまま `Optimizer.exe` と同じフォルダーに保存してください。最適化ツールはこのファイルを優先して使用します。

動画で紹介している Nexus と ReShade は同梱していません。XXMI を起動しただけでは DLSS 5 は有効になりません。

### ゲーム内の設定

テクスチャの品質は「最高」、モデルの品質は「高」以上に設定し、ボリュームフォグをオフにしてお試しください。ゲーム内でフレームレートを「無制限」にする場合は、ディスプレイのリフレッシュレートに合わせてドライバー側で上限を設定できます。例えば、144 Hz の場合は 144 FPS が目安です。FSR を使うと、 1280 × 720 で描画した映像を 1920 × 1080 に拡大できます。実際の描画解像度はプリセットによって異なります。

### RAM ディスク

作業の前に、ゲームとランチャーを終了してください。最適化ツールは、RAM ディスクの作成、手動起動、ログオン時の再構築を行う前に、移動済みのキャッシュへのリンクを確認します。移動先を特定できた場合は、元のパスを現在のユーザーの `%TEMP%` 配下にある通常のフォルダーに戻し、旧バージョンの自動修復タスクを無効にします。移動先のファイルはそのまま残ります。バックアップが競合した場合や、リンク先を特定できない場合は、処理を中止します。

旧バージョンで RAM ディスクを作成した場合は、旧バージョンの復元機能で元の状態に戻してから、新しいバージョンで RAM ディスクを作成し直してください。これにより、ログオン時に実行されるスクリプトが更新されます。

## [Mac 版 v2.3.2 · 日本版専用](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2)

Mac では日本版用に Wine の修正を適用したボトルを作成できます。修正済みのボトルも引き続き使えます。フレーム時間とキャッシュの変化を記録する機能を追加しました。通常の CrossOver では 4 通りの単体テストに成功しました。Wine 修正モードでは、超解像機能は外部 MetalFX プレビューのみご利用いただけます。ログイン、マップへの移動、プレイ中のフレームレートは未確認です。


[ARM64 ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/Azur-Promilia-JP-v2.3.2-mac-arm64.zip) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.2/SHA256SUMS.txt) · [動作環境と検証結果](docs/MAC-v2.3.2.ja.md) · [使い方](tools/mac-test-kit/README.ja.md) · [ソースコードとテスト](tools/mac-test-kit/) · [過去の検証記録](docs/MAC-SUPPORT.ja.md)

Apple M シリーズ搭載の Mac で、CrossOver を使って日本版のゲーム環境を複製するための専用ツールです。描画方式は DXMT と D3DMetal から選べます。macOS 13 以降、Rosetta 2、CrossOver、日本版のゲームクライアントをご用意ください。MetalFX の外部プレビューをご利用の場合は、macOS 15.2 以降が必要です。

M4 では 4 通りの描画設定で単体テストに成功しました。ゲームへのログインや実際のプレイ、ゲーム中のフレームレートはまだ確認できていません。

<details>
<summary>旧版 · Windows x64 v2.2.7 · 単体版と Foxo 同梱版</summary>

### [Windows x64 v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/SHA256SUMS.txt)

| 表示言語 | 最適化ツールのみ | 同梱版 · Optimizer + Foxo v0.6.2 |
| --- | --- | --- |
| English | [GUI · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-en.zip) | [Full · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-en.zip) |
| 日本語 | [GUI · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-ja.zip) | [Full · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-ja.zip) |
| 繁體中文 | [GUI · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-zh-TW.zip) | [Full · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-zh-TW.zip) |

いずれかの ZIP を新しいフォルダーに展開し、`Optimizer.exe` を起動します。同梱版には日本語を簡体字中国語に翻訳する Foxo v0.6.2 が含まれます。「画面翻訳」を選ぶか、`Foxo/Foxo.exe` を起動してください。どちらにも BAT スクリプトは含まれません。

Foxo 単体 v0.6.2 · [ポータブル版](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo-OCR-JP-win-x64-v0.6.2.zip) · [更新用 EXE](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo.exe)

</details>

## Windows 版の使い方

日本語版をご利用の場合は、ファイル名が **-ja.zip** で終わるファイルをダウンロードしてください。英語版と繁体字中国語版もあります。簡体字中国語はドキュメントのみです。更新は GitHub Releases からご確認いただけます。

**ツール紹介動画 (YouTube)** · [中文](https://youtube.com/watch?v=0kyk1XeCL9o&feature=youtu.be) · [English](https://www.youtube.com/watch?v=WTBhEeQLDuM) · [日本語](https://www.youtube.com/watch?v=DDmrg0ne4tQ)

> **Windows の初期設定では、発行元が信頼されていないと表示される場合があります。** 配布ファイルには自己署名証明書を使用しています。本ツールは Windows の証明書の信頼設定を変更しません。
>
> ご自身の Windows ユーザーアカウントでこの署名を信頼する場合は、証明書の SHA-256 ハッシュ値を照合してから、必要に応じて手動でインポートしてください。 [自己署名証明書の確認と信頼設定](docs/SIGNING.ja.md)

起動するクライアントは画面左上のカードで選択できます。表示言語と記録時間は「設定」で変更できます。キャッシュの削除対象は使用中の保存先にある `.spcb` ファイルです。RAM キャッシュのバックアップは保持します。

「設定」→「ソフトウェア更新」で最新版を確認できます。「GitHub Releases」を選ぶと配布ページが開きます。

ゲームクライアントを選んだら、左側の「最適化してゲームを起動」をクリックしてください。右側にはキャッシュの確認や削除などの操作が並びます。互換モードで日本版を選ぶと、ゲームが終了してしまうのを防ぐため、ランチャーを開いたままにします。画面の描画には GPU を優先し、利用できない場合や描画中に問題が発生した場合は、自動でソフトウェア描画に切り替えます。使用中の GPU や切り替え時のエラーコードは「実行ログ」で確認できます。

「実行ログ」右上の矢印をクリックし、「ログを書き出す」を選ぶと、保存先がエクスプローラーで開きます。処理に失敗した場合も、ログは自動で保存されます。GitHub でご報告の際は、ご利用のサーバー、再現手順、期待した結果と実際の結果をお知らせください。ログに含まれる個人用フォルダーのパスをご確認のうえ、ファイルを添付してください。

初期設定では互換モードが有効です。起動ボタンを押すと公式ランチャーが開きます。互換モードを無効にすると、選択したサーバーのゲームを `-start=azurpromilia_launcher` 引数付きで直接起動します。直接起動時は「ランチャーを保持」を変更できません。更新やログインにランチャーが必要な場合や、直接起動できない場合は、互換モードを再度有効にしてください。互換モードでは、台湾版と韓国版の「ランチャーを保持」を個別に設定できます。設定はツールを終了するまで保持されます。日本版ではゲームが終了するのを防ぐため、「ランチャーを保持」は常に有効です。

互換モードを無効にしようとすると、確認画面が表示されます。15 秒後に、設定を変更するかキャンセルするかを選べます。

ソースから GUI をビルドする場合は、Visual Studio 2022 の「C++ によるデスクトップ開発」と Windows SDK をインストールし、リポジトリのルートで `.\gui\Build.ps1 -Language ja` を実行してください。

画面、メニュー、ダイアログ、ログには、同梱の源ノ角ゴシック（Source Han Sans）を使用しています。本文は 400、強調表示は 600、見出しは 700 です。フォントは無償で商用利用でき、インストールは不要です。 [フォントのライセンス](LICENSE-Source-Han-Sans.txt)

## バージョン履歴

<details>
<summary>Windows 版の一覧（新しい順） · v2.3.2</summary>

| バージョン | 種類 | 主な変更点 |
| --- | --- | --- |
| [v2.3.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) | Windows x64 | Windows 版と Mac 版を同時に公開。従来の機能を維持 |
| [v2.3.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.1) | GUI 正式版 | XXMI の解説動画と起動ボタンを追加。GeForce RTX 向けに NVIDIA App の推奨設定を掲載 |
| [v2.3.0 LTSC](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0) | GUI 正式版 | 台湾版ランチャーの検出と RAM ディスクのバックグラウンド処理を修正 |
| [v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) | GUI 正式版 | 最適化に失敗した際の設定の復元と Foxo 同梱版の配布 |
| [v2.2.7-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7-beta.1) | GUI ベータ版 | 最適化に失敗した際の設定の復元と起動確認 |
| [v2.2.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.6) | GUI 正式版 | RAM ディスクの操作を追加し、キャッシュ管理を統合 |
| [v2.2.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.5) | GUI 正式版 | 表示言語の選択と日本版ランチャーの検出を改善 |
| [v2.2.3](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.3) | GUI 正式版 | 日本版ランチャーの検出と起動を修正 |
| [v2.2.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.2) | GUI 正式版 | 直接起動と公式ランチャー経由の起動を選択可能に |
| [v2.2.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.1) | GUI 正式版 | どちらの起動モードでも公式ランチャーを使用 |
| [v2.2.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.0) | GUI 正式版 | GitHub で更新を手動確認 |
| [v2.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.1.0) | GUI 正式版 | システム設定の変更に失敗しても起動を続行可能に |
| [v2.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0) | GUI 正式版 | プロセスとディスクの情報を性能記録の CSV に追加 · [操作ガイド · v2.0.0](docs/GUI-v2.0.0.ja.md) |
| [v2.0.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0-beta.1) | GUI ベータ版 | 直接起動と互換モード |
| [v1.3.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.3.0-beta.1) | GUI ベータ版 | 起動ボタンを独立させ、日本版ランチャーを常に保持 |
| [v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1) | GUI ベータ版 | 実行ファイルとログのバージョン表記を統一 |
| [v1.2.0-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.2) | GUI ベータ版 | ダイアログの外観を統一し、ログフォルダーを開くボタンを追加 |
| [v1.2.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.1) | GUI ベータ版 | C 言語で実装した操作画面とログの書き出し |
| [v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) | スクリプト正式版 | 日本版の起動時に Foxo と連携 |
| [v1.0.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.2) | スクリプト正式版 | 起動前の確認と Game DVR 設定の再確認 |
| [v1.0.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1) | スクリプト正式版 | 日本語メニューと単体の性能モニター |
| [v1.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0) | スクリプト正式版 | キャッシュの削除・移行と動作設定の調整 |

</details>

<details>
<summary>Mac 版と過去の検証版（新しい順） · v2.3.2</summary>

| バージョン | 種類 | 主な変更点 |
| --- | --- | --- |
| [v2.3.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.2) | Mac ARM64 | 日本版向けの Wine の修正とフレーム時間・キャッシュの記録 |
| [v1.1.0-mac](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0-mac) | Apple シリコン搭載 Mac 向け日本版ツール | [4 言語の画面表示、DXMT と D3DMetal の切り替え、MetalFX の外部プレビューに対応](docs/MAC-v1.1.0-mac.ja.md) |
| [v1.0.0-mac](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0-mac) | 日本版検証ツール | 日本版の動作検証ツールと 4 言語の導入ガイド |
| [v2.3.0-mac-beta.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.7) | Mac ベータ版 | 導入・レポート作成・削除を SwiftUI アプリに集約 |
| [v2.3.0-mac-beta.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.6) | Mac ベータ版 | DXMT キャッシュのバックアップと容量レポート |
| [v2.3.0-mac-beta.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.5) | Mac ベータ版 | Apple シリコン搭載 Mac で日本版のログイン画面を検証 |
| [v2.3.0-mac-beta.4](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.4) | Mac ベータ版 | Intel Mac の Boot Camp 環境向けに読み取り専用の診断ツールを配布 |
| [v2.3.0-mac-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.2) | Mac ベータ版 | Apple シリコン搭載 Mac で CPU の互換性を検証 |
| [v2.3.0-mac-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0-mac-beta.1) | Mac ベータ版 | Intel Mac での Boot Camp 検証計画 |

</details>

**[安定版スクリプト v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0)** · 配布版の BAT メニューを使う場合は、展開先の `Start-Optimized.bat` をダブルクリックしてください。ツール一覧で **［1］** を選ぶと、モード選択画面が開きます。処理が終わると同じ画面に戻ります。ツール一覧に戻るには **［0］** を選んでください。

## キャッシュの増加とカクつき

PC 版『アズールプロミリア』でよくある次の 2 つの問題に対処できます。

1. **シェーダーキャッシュによる空き容量の減少**　起動時に `%TEMP%` へ約 **450 MB** の `ShaderProgramCodeCache` が書き込まれることがあります。ゲーム側の削除処理は容量を基準に行われるため、古いファイルが残る場合があります。本ツールでキャッシュの確認・削除・移行ができます。
   - 参考動画：[C ドライブの空き容量とキャッシュの関係（中国語）](https://www.bilibili.com/video/BV1C714zyEs7/)
2. **動作がカクつく場合**は、CPU、メモリ、GPU の使用状況を記録してみてください。設定を一つずつ変更し、同じ場面で比較すると、原因を絞り込みやすくなります。
   - 参考動画：[技術解説：性能問題の本当の原因](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[ランチャーを終了すると快適になる理由](https://www.bilibili.com/video/BV1js11zXEBd)

日本語の配布パッケージでは、起動には `Start-Optimized.bat`、復元には `Restore-Performance.bat`、性能の記録には `Performance-Monitor.bat` を使用します。ソースから直接使用する場合は、それぞれ `-ja.bat` で終わるファイルを選んでください。一部の詳細ツールや Windows のシステムメッセージは、英語またはシステムの表示言語で表示される場合があります。

## Foxo で画面を翻訳する

「画面翻訳」から Foxo を起動すると、ゲーム画面の日本語を簡体字中国語に翻訳できます。

1. [Foxo v0.7.2 ポータブル版](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo-OCR-JP-win-x64-v0.7.2.zip) をダウンロードし、書き込み可能なフォルダーに展開してください。すでに Foxo をお使いの場合は、この手順を省略できます。
2. ポータブル版には、日本語から簡体字中国語への翻訳に使う辞書と、2 種類の日本語 OCR モデルが含まれています。
3. 「画面翻訳」をクリックします。案内が表示されたら「フォルダーを選んで起動」をクリックし、`Foxo.exe` があるフォルダーを選んでください。次回からは直接起動できます。Foxo のフォルダーを移動した場合は、設定の「Foxo の導入と保存先」から選び直せます。

Foxo でアプリのウィンドウを翻訳するモードを選び、対象のゲームウィンドウを指定してください。既定では、辞書にない認識結果が MyMemory に送信されます。

BAT の［5］では Foxo のソース版を使用します。セットアップは [v1.1.0 の手順](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0/README.ja.md)をご覧ください。BAT は通常の権限で開いてください。最適化に必要な管理者権限は別途要求されます。

### Foxo よくある質問

**どの ZIP を選べばよいですか？**

ご希望の言語の v2.3.2 をダウンロードしてください。翻訳機能を使う場合は Foxo も別途ご用意ください。旧版の v2.2.7 同梱版（Full）には Foxo v0.6.2 が含まれています。

**「画面翻訳」が反応しない、または旧版が開く場合は？**

Foxo のフォルダーにある `Foxo.exe` を直接起動してください。起動できた場合は、設定の「Foxo の導入と保存先」でそのフォルダーを選び直してください。ファイルが不足している場合は ZIP の SHA-256 を確認し、新しいフォルダーに展開してください。

**Foxo だけを更新するには？**

Foxo の設定からソフトウェアの更新を確認できます。手動で更新する場合は Foxo を終了し、[v0.7.2 の実行ファイル](https://github.com/ExpGiftia/Foxo/releases/download/v0.7.2/Foxo.exe) で `Foxo.exe` だけを置き換えてください。設定、辞書、モデルはそのまま残してください。

**モデルを読み込めない、または文字を認識できない場合は？**

`Foxo.exe` と同じ階層の `models/ocr/` にモデルがなければ、Foxo のポータブル版をもう一度展開してください。読み込み済みならゲームウィンドウを選び直し、読みやすい日本語メニューを表示して、Foxo のパフォーマンス設定で日本語モデル 2 種を切り替えて比較してみてください。

**国際版に簡体字中国語の ZIP がないのはなぜですか？**

国際版の表示言語は英語、日本語、繁体字中国語の 3 種です。簡体字中国語は文書のみです。表示言語を変えても Foxo の翻訳方向は日本語から簡体字中国語のままです。

## 対応サーバーと検証状況（2026-11-30 時点）

| サーバー | パブリッシャー | クライアント | キャッシュフォルダー（自動検出） | 検証状況 |
|---|---|---|---|---|
| 日本 | Yostar | `AzurPromiliaJP.exe` / `AZUPRO_JP_Gamelauncher.exe` | `%TEMP%\YostarJP\AzurPromiliaJP\ShaderProgramCodeCache` | ✅ 実機で検証済み |
| 台湾 | JIMI | `AzurPromilia*.exe` / `launcher*.exe` | `%TEMP%\manju\AzurPromilia\...` または `%TEMP%\manjuu\...` — **どちらのパターンにも対応** | ✅ コミュニティ報告（PTT/バハムート/NGA）に基づき対応 |
| 韓国 | Nexon | `AzurPromilia*.exe`（公式サイトの GAME START から導入） | 正確なフォルダー名は公開されていません — **自動検出**：`%TEMP%\nexon\` 配下の `AzurPromilia*` フォルダーにも対応 | ⚠️ **実機未検証**。挙動が異なる場合は GitHub の Issues からお知らせください |
| グローバル版 | 未定 | 未定 | 未定 | ⏳ 未リリース（2027 年予定）。リリース後に要検証 |

> 中国本土サーバー（簡体字版「蓝色星原：旅谣」）は可能な限り自動検出の対象から除外しています。中国本土サーバー対応版は姉妹プロジェクト `蓝色星原一键优化` をご覧ください。

## 安全性について（重要）

本ゲームはカーネルレベルのアンチチート **Tencent ACE** を搭載しています。このツールキットが行うのは**システムレベルの操作のみ**で、主な機能は次のとおりです。

- 電源プランの切り替え（高パフォーマンス）
- 互換モードでは、対応するクライアントのゲーム画面が表示された後に、検出できたランチャーを終了します。
- ゲームプロセスの優先度変更（Windows 標準 API）
- 現在のユーザーの Game DVR キャプチャ設定をオフにし、書き込み後に値を確認
- Windows Defender の除外設定（対象のゲームフォルダーなどへのリアルタイムスキャンの負荷を軽減）
- シェーダーキャッシュの削除 / 別ドライブへの移行（削除してもゲームが自動で再生成するため安全です）

**インジェクションやゲームファイル・メモリ・通信・セーブデータの改変は一切行いません**。ゲームの利用規約については、運営元の最新の案内をご確認ください。OptiScaler や ReShade などのインジェクション系ツールは、このゲーム環境では**使用しないでください**。

## フォルダー構成 · BAT

```text
Start-Optimized.bat
Restore-Performance.bat
Performance-Monitor.bat
tools/
docs/
```

## BAT 版のクイックスタート

**BAT 版の初期設定（必要な項目のみお試しください）**

```powershell
# 1) キャッシュフォルダーを別ドライブへ移行（推奨。表示された移行先を使う場合は Enter キーを押してください）
.\Start-Optimized.bat Move-Cache-to-Other-Drive

# 2) ログオン時の自動修復を導入（削除されたジャンクションを次回のログオン時に復元）
.\Start-Optimized.bat Login-Healer -Install

# 3) 初回のみのシステム設定（UAC が表示されます）
.\Start-Optimized.bat System-Setup

# 4) 次回からはツール一覧を開き、［1］を選んでください
.\Start-Optimized.bat
```

## Start-Optimized のメニュー

```
[1] キャッシュの削除のみ
[3] キャッシュを削除せずに最適化してゲームを起動
[4] パフォーマンス設定のみ適用
[5] 日本版を Foxo と一緒に起動（ソース版を使用）
[6] 互換モードを切り替える
[0] ツール一覧に戻る
```

モード 3 では、電源プランなどを調整してゲームを起動します。ゲームプロセスの既定の優先度は「高」です。

複数のクライアントが検出された場合は、検出結果の先頭にあるクライアントを起動します。モードを指定して直接実行することもできます。

```powershell
.\Start-Optimized.bat -Mode 1 -DryRun  # 削除量のプレビューのみ
.\Start-Optimized.bat -DetectOnly      # 検出結果の表示のみ
```

| 引数 | 説明 |
|---|---|
| `-Mode 1/3/4/5/0` | メニューをスキップして該当モードを直接実行 |
| `-DryRun` | クリーンアップをプレビューのみにする |
| `-WaitSeconds N` | ゲームプロセスを待つ最大秒数（既定 180） |
| `-Priority High/AboveNormal/Normal` | ゲームプロセスの優先度（既定 High） |
| `-ServerKey` | JP・TW・KR から選択 |
| `-CompatibilityMode` | 今回のみ公式ランチャーを使用する |
| `-KeepLauncher` | 互換モードでランチャーを開いたままにする |
| `-ShutdownWsl` | WSL2 も終了してメモリを解放 |

互換モードを有効にすると、日本版ではゲームの起動時も、最適化だけを実行する場合も、ランチャーを起動したままにします。動作確認では、ランチャーを終了するとゲームも終了しました。ほかのサーバーでもランチャーを起動したままにするには、`-KeepLauncher` を指定してください。

起動前に、検出されたクライアントと起動ファイルを確認します。互換モードでは、ランチャーの起動とゲームプロセスの検出を個別に表示します。起動に失敗した場合は、警告を確認してモード選択画面からもう一度お試しいただけます。Game DVR の確認対象は現在のユーザーのレジストリ設定値です。実行中の録画が停止したかどうかは確認しません。

## キャッシュだけを削除する

パフォーマンス設定を変更せず、ゲームも起動せずにキャッシュだけを削除するには、次のコマンドを実行してください。

```powershell
.\Start-Optimized.bat Clean-Cache          # クリーンアップを実行
.\Start-Optimized.bat Clean-Cache -DryRun  # プレビューのみ
```

キャッシュフォルダー（日本 `%TEMP%\YostarJP\AzurPromiliaJP`、台湾 `%TEMP%\manju\AzurPromilia` / `%TEMP%\manjuu\AzurPromilia`、韓国 `%TEMP%\nexon\AzurPromilia*`）、ゲーム/ランチャーの起動状態、インストール済みクライアント（レジストリとディスクの走査による検出、表示のみ）を**すべて自動検出**します。通常はパスを指定する必要はありません。キャッシュの削除は安全で、ゲームが自動で再生成します。アカウントやセーブデータには影響しません。キャッシュが別ドライブに移行済み（ジャンクション）の場合、中のファイルだけを削除し、**ジャンクションは保持**します。

## ツール一覧

ゲーム中に `Performance-Monitor.bat` を起動すると、CPU・メモリ・GPU の使用状況を約 5 分間記録します。CSV はプロジェクトのフォルダーに保存されます。

| スクリプト | 用途 | 実行タイミング |
|---|---|---|
| Start-Optimized | 最適化してゲームを起動 | プレイ前 |
| Clean-Cache | キャッシュのクリーンアップのみ | 空き容量を確保したいとき |
| Optimize-Performance | 最適化のみ（起動しない） | ゲーム起動後 / 手動起動時 |
| Restore-Performance | 電源プランと優先度を戻す | プレイ後 |
| System-Setup | Defender 除外 + ゲーム DVR 無効化 | 初回のみ（管理者） |
| Performance-Diagnostics | CPU/メモリ/GPU をサンプリング | カクつき調査時 |
| Cache-Monitor | 1 回あたりの書き込み量を計測 | 問題を数値化したいとき |
| Move-Cache-to-Other-Drive | キャッシュをシステムドライブ外へ | 初回 / ジャンクション消失後 |
| Login-Healer | ログオン時にジャンクションを自動修復 | 初回のみ（導入） |

## ゲーム内設定の調整例

- DLSS でフレームレートが落ちる場合は、FSR またはネイティブ解像度と TAA をお試しください。一度に一つずつ変更すると比較しやすくなります。
- 適応解像度（動的解像度）をオフにしてください。
- フレームレート上限をモニターのリフレッシュレートに合わせて、ゲーム内の垂直同期をオフにし、必要に応じてグラフィックスドライバー側の同期設定もお試しください。
- 長時間プレイして動作が重くなった場合は、ゲームをいったん終了してから再起動し、改善するかご確認ください。

## 動作環境

- Windows 10 / 11（64 ビット）
- Windows PowerShell 5.1（標準搭載）
- スクリプトは **UTF-8（BOM 付き）** のため、PowerShell 5.1 でそのまま文字化けせず動作します
- **Windows 11 について**：Modern Standby（S0）搭載のノート PC では「高パフォーマンス」プランが非表示の場合があります。その場合、スクリプトは「究極のパフォーマンス」への切り替え、またはプランの作成（要管理者権限）を自動で試みます。それでも失敗する場合は、設定 > システム > 電源 の「電源モード」を「最適なパフォーマンス」にしてください。
- モード 3 と、ゲームプロセスの起動を待つ最適化ツールでは、必要に応じて管理者権限を求めます。キャッシュの削除、検出結果の表示、電源プランのみの変更では、権限の昇格は求めません。

## 設定とキャッシュの保存先を復元する

ゲームとランチャーを終了してから、`Restore-Performance.bat` をダブルクリックしてください。

- **1** すべて復元（既定）
- **2** パフォーマンス設定のみ復元
- **3** キャッシュの保存先のみ復元
- **0** 終了

キャッシュの保存先を復元する場合は、表示されたジャンクションと自動修復タスクを確認し、`YES` と入力してください。移行先のキャッシュはそのまま残ります。

## よくある質問

**Q：アンチチートとの関係を教えてください。**

すべてシステムレベルの設定であり、インジェクションやゲームの改変は行いません。「安全性について」をご覧ください。

**Q：どのサーバーに対応していますか？**

日本（Yostar）、台湾（JIMI）、韓国（Nexon）です。上記の対応表をご覧ください。グローバル版は 2027 年リリース予定で、キャッシュフォルダーが異なる場合は `tools/lib/Azur-Tools.psm1` の `Get-AzurCachePaths` への追記を歓迎します。

**Q：キャッシュを削除すると読み込みが遅くなりませんか？**

本作では起動時にキャッシュが再生成されます。キャッシュを残したい場合はメニューのモード 3 を使ってください。

**Q：クライアントが検出されません。**

レジストリのアンインストール情報と、各固定ディスクの `YostarGames` / `AzurPromilia` / `Nexon` フォルダーを走査します。特殊な場所にインストールしている場合は、手動でゲームを起動してから `.\Start-Optimized.bat Optimize-Performance` を実行してください。

**Q：C ドライブにキャッシュが戻ってしまいました。**

クリーナーソフトがジャンクションを削除した可能性があります。`.\Start-Optimized.bat Move-Cache-to-Other-Drive` を再実行するか、`.\Start-Optimized.bat Login-Healer -Install` でログオン時の自動修復を導入してください。

**Q：Defender の除外設定を解除するにはどうすればよいですか？**

Defender の除外設定を解除するには、管理者権限で `.\Start-Optimized.bat System-Setup -Remove` を実行してください。

**Q：スクリプトの署名はどのように確認できますか？**

PowerShell スクリプトとモジュールには、自己署名証明書を使った Authenticode 署名が付いています。Windows は既定ではこの発行元を信頼しません。配布パッケージには公開証明書 [AzurPromilia-CodeSigning.cer](AzurPromilia-CodeSigning.cer) と、BAT ファイルなどのハッシュを記載した `SHA256SUMS.txt` が含まれています。

## 出典

- 動画：[BV1C714zyEs7](https://www.bilibili.com/video/BV1C714zyEs7/)、[BV1xv1Nz9Ewf](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[BV1js11zXEBd](https://www.bilibili.com/video/BV1js11zXEBd)
- [PTT：SSD への異常な読み書きの問題](https://pttweb.tw/C_Chat/M.1795713708.A.86D)（台湾 `%TEMP%\manju\AzurPromilia`、日本 `%TEMP%\YostarJP\AzurPromiliaJP`）
- [PTT 返信：日本/台湾のフォルダーの違い](https://pttweb.tw/C_Chat/M.1795714607.A.276)
- [AAYYY：PC 版のカクつき対処（台湾 manjuu フォルダーの肥大化）](https://www.aayyy.net/藍色星原-旅謠/藍色星原-旅謠-pc-掉幀卡頓怎麼辦-配置需求-ssd-讀寫與常見問題排查一次看/)
- [NGA：中国本土以外は起動ごとにシェーダーキャッシュ再生成](https://ngabbs.com/read.php?tid=47993201)
- [NGA：PC 版プレイヤーは全員 C ドライブの確認を](https://ngabbs.com/read.php?tid=47997774)
- [TapTap：ディスクを削るバグ](https://www.taptap.cn/moment/875401334814149512)
- [MMORPGBR：グローバル版は 2027 年予定。Yostar(日)/Nexon(韓)/JIMI(台)/Manjuu(中)](https://mmorpgbr.com.br/azur-promilia-ganha-data-de-lancamento-para-novembro-mas-versao-global-ficara-para-2027/)
- [Gameple：韓国版の事前ダウンロード情報](https://www.gameple.co.kr/news/articleView.html?idxno=217064)

## ライセンス

**コード**（`.ps1` / `.psm1` / `.bat`）は [PolyForm Noncommercial License 1.0.0](LICENSE-PolyForm-Noncommercial-1.0.0.md) に基づき、非商用目的でご利用いただけます。**ドキュメント**（README、リリースノートなど）には [CC BY-SA 4.0](LICENSE) が適用されます。
