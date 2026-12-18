<div align="center">

<img src="docs/assets/project-logo.png" width="144" height="144" alt="Azur Promilia Optimizer" />

# Azur Promilia PC 最適化ツール（日本版・韓国版・台湾版対応）

Windows でゲームの起動設定を調整し、シェーダーキャッシュを管理できます。カクつきが気になるときは、CPU、メモリ、GPU の使用状況を記録して原因を調べられます。

<a href="https://github.com/ExpGiftia/azur-promilia-optimizer/releases/latest">ダウンロード</a> · <a href="#クイックスタート">クイックスタート</a>

<a href="./README.zh-CN.md" lang="zh-CN">简体中文</a> · <a href="./README.zh-TW.md" lang="zh-TW">繁體中文</a> · <a href="./README.md" lang="en">English</a> · <strong>日本語</strong>

<a href="./LICENSE-PolyForm-Noncommercial-1.0.0.md">コード · PolyForm Noncommercial 1.0.0</a> &nbsp;|&nbsp; <a href="./LICENSE">ドキュメント · CC BY-SA 4.0</a>

</div>

### [Windows x64 v2.3.0 LTSC · 正式版](./RELEASE-NOTES.ja.md) · [GitHub](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.3.0) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/SHA256SUMS.txt)

[en ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-en.zip) · [ja ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-ja.zip) · [zh-TW ZIP](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.3.0/AzurPromilia-PC-Optimizer-GUI-v2.3.0-zh-TW.zip)

> 初回はメイン画面のガイドを最後まで進めてください。途中で閉じると次回も表示されます。完了後は設定から再表示できます。

1. 左の「クイック開始」がおすすめです。ゲーム内で画質を最高、上限を 120 FPS にし、垂直同期と DLSS をオフにして FSR を選択します。ガイドは設定を変更しません。
2. クライアントを選んで「最適化してゲームを起動」を押します。日本版のランチャーは閉じないでください。
3. 「詳細設定」の確認画面では「戻る」が初期選択です。「続行」の後は 3 秒ずつ待って 2 回確認すると、画質、キャッシュ移動、RAM ディスク、記録、復元の手順を確認できます。

テクスチャは最高、モデルは高以上、ボリュームフォグはオフにします。安定性を重視する場合は 60 FPS、無制限の場合はドライバー側で画面のリフレッシュレートに合わせます。FSR は例えば 1280 × 720 から 1920 × 1080 に再構成します。内部解像度は設定によって変わります。

ゲームとランチャーを終了してください。RAM ディスクの作成、手動起動、ログオン時の再構築前に移動済みのリンクを確認し、認識したパスを %TEMP% 配下の通常フォルダーに戻します。旧修復タスクを無効にし、移動先のファイルは残します。バックアップの競合や不明なリンクがある場合は停止します。 旧版の RAM ディスクは旧版で復元してから再設定すると、ログオン用スクリプトが更新されます。

> **Mac：** Apple シリコンは未対応です。ACE が ARM 上の PC クライアントを拒否します。現在は Intel Mac の Boot Camp 環境で Windows 10 を使用する場合のみ、動作確認をお願いしています。[対応状況とテスター募集](docs/MAC-SUPPORT.md) · **Intel x86 Mac のテスターを募集しています。**

### [Windows x64 v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/SHA256SUMS.txt)

| 表示言語 | 最適化ツールのみ | 同梱版 · Optimizer + Foxo v0.6.2 |
| --- | --- | --- |
| English | [GUI · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-en.zip) | [Full · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-en.zip) |
| 日本語 | [GUI · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-ja.zip) | [Full · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-ja.zip) |
| 繁體中文 | [GUI · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-zh-TW.zip) | [Full · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-zh-TW.zip) |

いずれかの ZIP を新しいフォルダーに展開し、`Optimizer.exe` を起動します。同梱版には日本語を簡体字中国語に翻訳する Foxo v0.6.2 が含まれます。「画面翻訳」を選ぶか、`Foxo/Foxo.exe` を起動してください。どちらにも BAT スクリプトは含まれません。

Foxo 単体 v0.6.2 · [ポータブル版](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo-OCR-JP-win-x64-v0.6.2.zip) · [更新用 EXE](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo.exe)

日本語版をご利用の場合は、ファイル名が **-ja.zip** で終わるファイルをダウンロードしてください。英語版と繁体字中国語版もあります。簡体字中国語はドキュメントのみです。更新は GitHub Releases からご確認いただけます。


**ツール紹介動画 (YouTube)** · [中文](https://youtube.com/watch?v=0kyk1XeCL9o&feature=youtu.be) · [English](https://www.youtube.com/watch?v=WTBhEeQLDuM) · [日本語](https://www.youtube.com/watch?v=DDmrg0ne4tQ)

> **Windows の初期設定では、発行元が信頼されていないと表示される場合があります。** 配布ファイルには自己署名証明書を使用しています。本ツールは Windows の証明書の信頼設定を変更しません。
>
> ご自身の Windows ユーザーアカウントでこの署名を信頼する場合は、証明書の SHA-256 ハッシュ値を照合してから、必要に応じて手動でインポートしてください。 [自己署名証明書の確認と信頼設定](docs/SIGNING.ja.md)

日本語版の ZIP ファイルをダウンロードし、中身をすべて展開してから、`Optimizer.exe` を起動してください。配布版はビルド済みで、64 ビット版 Windows でご利用いただけます。起動するクライアントは画面左上のカードで選択できます。表示言語と記録時間は「設定」で変更できます。キャッシュの削除対象は使用中の保存先にある `.spcb` ファイルです。RAM キャッシュのバックアップは保持します。

「設定」→「ソフトウェア更新」で最新版を確認できます。「GitHub Releases」を選ぶと配布ページが開きます。

ゲームクライアントを選んだら、左側の「最適化してゲームを起動」をクリックしてください。右側にはキャッシュの確認や削除などの操作が並びます。互換モードで日本版を選ぶと、ゲームが終了してしまうのを防ぐため、ランチャーを開いたままにします。画面の描画には GPU を優先し、利用できない場合や描画中に問題が発生した場合は、自動でソフトウェア描画に切り替えます。使用中の GPU や切り替え時のエラーコードは「実行ログ」で確認できます。

「実行ログ」右上の矢印をクリックし、「ログを書き出す」を選ぶと、保存先がエクスプローラーで開きます。処理に失敗した場合も、ログは自動で保存されます。GitHub でご報告の際は、ご利用のサーバー、再現手順、期待した結果と実際の結果をお知らせください。ログに含まれる個人用フォルダーのパスをご確認のうえ、ファイルを添付してください。

初期設定では互換モードが有効です。起動ボタンを押すと公式ランチャーが開きます。互換モードを無効にすると、選択したサーバーのゲームを `-start=azurpromilia_launcher` 引数付きで直接起動します。直接起動時は「ランチャーを保持」を変更できません。更新やログインにランチャーが必要な場合や、直接起動できない場合は、互換モードを再度有効にしてください。互換モードでは、台湾版と韓国版の「ランチャーを保持」を個別に設定できます。設定はツールを終了するまで保持されます。日本版ではゲームが終了するのを防ぐため、「ランチャーを保持」は常に有効です。

互換モードを無効にしようとすると、確認画面が表示されます。15 秒後に、設定を変更するかキャンセルするかを選べます。

**[国際版 GUI v2.0.0（旧版）](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0)** · [操作ガイド · v2.0.0](docs/GUI-v2.0.0.ja.md)

[安定版スクリプト v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0)

<details>
<summary>すべてのバージョン（バージョン番号の降順）</summary>

| バージョン | 公開形式 |
| --- | --- |
| [v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) | GUI 正式版 |
| [v2.2.6](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.6) | GUI 正式版 |
| [v2.2.5](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.5) | GUI 正式版 |
| [v2.2.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.2) | GUI 正式版 |
| [v2.2.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.1) | GUI 正式版 |
| [v2.2.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.0) | GUI 正式版 |
| [v2.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.1.0) | GUI 正式版 |
| [v2.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0) | GUI 正式版 |
| [v2.0.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.0.0-beta.1) | GUI プレビュー版 |
| [v1.3.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.3.0-beta.1) | GUI プレビュー版 |
| [v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1) | GUI 版（プレリリース） |
| [v1.2.0-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.2) | GUI 版（プレリリース） |
| [v1.2.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.1) | GUI 版（プレリリース） |
| [v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) | スクリプト版（正式版） |
| [v1.0.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.2) | スクリプト版（正式版） |
| [v1.0.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1) | スクリプト版（正式版） |
| [v1.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0) | スクリプト版（正式版） |

</details>

ソースから GUI をビルドする場合は、Visual Studio 2022 の「C++ によるデスクトップ開発」と Windows SDK をインストールし、リポジトリのルートで `.\gui\Build.ps1 -Language ja` を実行してください。

画面、メニュー、ダイアログ、ログには、同梱の源ノ角ゴシック（Source Han Sans）を使用しています。本文は 400、強調表示は 600、見出しは 700 です。フォントは無償で商用利用でき、インストールは不要です。 [フォントのライセンス](LICENSE-Source-Han-Sans.txt)

配布版の BAT メニューを使う場合は、展開先の `Start-Optimized.bat` をダブルクリックしてください。ツール一覧で **［1］** を選ぶと、モード選択画面が開きます。処理が終わると同じ画面に戻ります。ツール一覧に戻るには **［0］** を選んでください。

『アズールプロミリア』(Azur Promilia) の PC 版のキャッシュ管理と動作設定の調整に使える PowerShell ツールキットです（日本・韓国・台湾の各サーバー向け）。

1. **シェーダーキャッシュがシステムドライブの空き容量を圧迫する**：以前のバージョンでは、起動のたびに約 **450 MB** のキャッシュが `%TEMP%` に書き込まれ、古いファイルが残ることがありました。この問題はゲーム側で修正されました。以前のキャッシュの確認・削除や保存先の移行には、引き続き本ツールをご利用いただけます。
   - 参考動画：[C ドライブの空き容量とキャッシュの関係（中国語）](https://www.bilibili.com/video/BV1C714zyEs7/)
2. **動作がカクつく場合**は、CPU、メモリ、GPU の使用状況を記録してみてください。設定を一つずつ変更し、同じ場面で比較すると、原因を絞り込みやすくなります。
   - 参考動画：[技術解説：性能問題の本当の原因](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[ランチャーを終了すると快適になる理由](https://www.bilibili.com/video/BV1js11zXEBd)

日本語の配布パッケージでは、起動には `Start-Optimized.bat`、復元には `Restore-Performance.bat`、性能の記録には `Performance-Monitor.bat` を使用します。ソースから直接使用する場合は、それぞれ `-ja.bat` で終わるファイルを選んでください。一部の詳細ツールや Windows のシステムメッセージは、英語またはシステムの表示言語で表示される場合があります。

## Foxo で画面を翻訳する

「画面翻訳」から Foxo v0.6.2 を起動すると、ゲーム画面の日本語を簡体字中国語に翻訳できます。

1. 同梱版をお使いの場合はダウンロード不要です。それ以外の場合は [Foxo の ZIP](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo-OCR-JP-win-x64-v0.6.2.zip) を書き込み可能なフォルダーに展開します。
2. ポータブル版には、日本語から簡体字中国語への翻訳に使う辞書と、2 種類の日本語 OCR モデルが含まれています。
3. 「画面翻訳」をクリックします。案内が表示されたら「フォルダーを選んで起動」をクリックし、`Foxo.exe` があるフォルダーを選んでください。次回からは直接起動できます。Foxo のフォルダーを移動した場合は、設定の「Foxo の導入と保存先」から選び直せます。

Foxo でアプリのウィンドウを翻訳するモードを選び、対象のゲームウィンドウを指定してください。既定では、辞書にない認識結果が MyMemory に送信されます。

BAT の［5］では Foxo のソース版を使用します。セットアップは [v1.1.0 の手順](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0/README.ja.md)をご覧ください。BAT は通常の権限で開いてください。最適化に必要な管理者権限は別途要求されます。

### Foxo よくある質問

**どの ZIP を選べばよいですか？**

Foxo をお持ちの場合や翻訳が不要な場合は最適化ツール単体を選びます。初めて翻訳を使う場合は同梱版（Full）を展開し、`Foxo/` フォルダーを丸ごと残してください。

**「画面翻訳」が反応しない、または旧版が開く場合は？**

展開した同梱版の `Foxo/Foxo.exe` を直接起動します。起動できたら、設定の「Foxo の導入と保存先」でその実行ファイルがあるフォルダーを選び直します。ファイルが足りない場合は ZIP の SHA-256 を確認し、新しいフォルダーに展開してください。

**Foxo だけを更新するには？**

Foxo の設定でソフトウェア更新を確認します。安定版を手動で更新する場合は Foxo を終了し、上記の更新用 EXE で `Foxo.exe` だけを置き換えます。設定、辞書、モデルは残してください。

**モデルを読み込めない、または文字を認識できない場合は？**

`Foxo.exe` と同じ階層の `models/ocr/` にモデルがなければ、同梱版を再展開します。読み込み済みならゲームウィンドウを選び直し、読みやすい日本語メニューを表示して、Foxo のパフォーマンス設定で日本語モデル 2 種を切り替えて比較してください。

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

## フォルダー構成

```text
Optimizer.exe
Start-Optimized.bat
Restore-Performance.bat
Performance-Monitor.bat
tools/
docs/
```

## クイックスタート

ZIP ファイルをすべて展開し、`Optimizer.exe` を起動してください。日本版では、公式ランチャーを開いたままにしてください。RAM ディスクは任意の機能です。ご利用になる場合は、先に[設定手順と注意事項](RELEASE-NOTES.ja.md)をご覧ください。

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

- DLSS をお使いの場合は、いったんオフにし、FSR またはネイティブ解像度と TAA の組み合わせで改善するかお試しください。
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
