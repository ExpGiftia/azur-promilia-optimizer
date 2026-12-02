# Azur Promilia PC 最適化ツール（国際サーバー版：日本 / 韓国 / 台湾）

[![English](https://img.shields.io/badge/Language-English-2ea44f)](README.md) [![日本語](https://img.shields.io/badge/Language-日本語-e36209)](README.ja.md) [![繁體中文](https://img.shields.io/badge/Language-繁體中文-ea4aaa)](README.zh-TW.md) [![简体中文](https://img.shields.io/badge/Language-简体中文-b07219)](README.zh-CN.md)
[![Docs: CC BY-SA 4.0](https://img.shields.io/badge/Docs-CC%20BY--SA%204.0-lightgrey)](LICENSE) [![Code: PolyForm Noncommercial 1.0.0](https://img.shields.io/badge/Code-PolyForm%20Noncommercial%201.0.0-blue)](LICENSE-PolyForm-Noncommercial-1.0.0.md)

**ツール紹介動画 (YouTube)** · [中文](https://youtube.com/watch?v=0kyk1XeCL9o&feature=youtu.be) · [English](https://www.youtube.com/watch?v=WTBhEeQLDuM) · [日本語](https://www.youtube.com/watch?v=DDmrg0ne4tQ)

> **Windows の既定の設定では、発行元が信頼されていないと表示される場合があります。** 自己署名証明書は既定では信頼されません。本ツールは Windows の証明書の信頼設定を変更しません。
>
> ご自身の Windows ユーザーアカウントでこの署名を信頼する場合は、証明書の SHA-256 ハッシュ値を照合してから、必要に応じて手動でインポートしてください。 [自己署名証明書の確認と信頼設定](docs/SIGNING.ja.md)

ZIP ファイルを展開し、`Start-Optimized-ja.bat` をダブルクリックしてください。ツール一覧で **［1］** を選ぶと、モード選択画面が開きます。処理が終わると同じ画面に戻ります。ツール一覧に戻るには **［0］** を選んでください。

『アズールプロミリア』(Azur Promilia) の PC 版のキャッシュ管理と動作設定の調整に使える PowerShell ツールキットです（日本 / 韓国 / 台湾の各サーバー向け）。

1. **シェーダーキャッシュがシステムドライブの空き容量を圧迫する**：起動のたびに約 **450 MB** の `ShaderProgramCodeCache` が `%TEMP%` に書き込まれ、古いファイルは削除されません。数日で数 GB の容量を使うことがあります。
   - 参考動画：[你的C盘正在被蓝色星原无限塞屎（Bilibili）](https://www.bilibili.com/video/BV1C714zyEs7/)
2. **カクつき**：ボトルネックは **GPU ではありません**。CPU のシングルスレッド性能とメモリ、そしてエンジン自体が原因です。ランチャーがバックグラウンドで CPU/メモリを消費し、DLSS に不具合があり、プレイ時間が長いほどメモリリークで重くなります。
   - 参考動画：[技術解説：性能問題の本当の原因](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[ランチャーを終了すると快適になる理由](https://www.bilibili.com/video/BV1js11zXEBd)

日本語で操作する場合は、起動時に `Start-Optimized-ja.bat`、復元時に `Restore-Performance-ja.bat` を実行してください。一部の詳細ツールや Windows のシステムメッセージは、英語またはシステムの表示言語で表示される場合があります。

[スクリプト版（正式版） v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) · [GUI 版（プレリリース） v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1)

<details>
<summary>すべてのバージョン（バージョン番号の降順）</summary>

| バージョン | 公開形式 |
| --- | --- |
| [v1.2.1-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.1-beta.1) | GUI 版（プレリリース） |
| [v1.2.0-beta.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.2) | GUI 版（プレリリース） |
| [v1.2.0-beta.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.2.0-beta.1) | GUI 版（プレリリース） |
| [v1.1.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0) | スクリプト版（正式版） |
| [v1.0.2](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.2) | スクリプト版（正式版） |
| [v1.0.1](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1) | スクリプト版（正式版） |
| [v1.0.0](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.0) | スクリプト版（正式版） |

</details>

## 対応サーバーと検証状況（2026-11-30 時点）

| サーバー | パブリッシャー | クライアント | キャッシュフォルダ（自動検出） | 検証状況 |
|---|---|---|---|---|
| 日本 | Yostar | `AzurPromiliaJP.exe` / `AZUPRO_JP_Gamelauncher.exe` | `%TEMP%\YostarJP\AzurPromiliaJP\ShaderProgramCodeCache` | ✅ 実機で検証済み |
| 台湾 | JIMI | `AzurPromilia*.exe` / `launcher*.exe` | `%TEMP%\manju\AzurPromilia\...` または `%TEMP%\manjuu\...` — **どちらのパターンにも対応** | ✅ コミュニティ報告（PTT/バハムート/NGA）に基づき対応 |
| 韓国 | Nexon | `AzurPromilia*.exe`（公式サイトの GAME START から導入） | 正確なフォルダ名は公開されていません — **自動検出**：`%TEMP%\nexon\` 配下の `AzurPromilia*` フォルダにも対応 | ⚠️ **実機未検証**。挙動が異なる場合は GitHub の Issues からお知らせください |
| グローバル版 | 未定 | 未定 | 未定 | ⏳ 未リリース（2027 年予定）。リリース後に要検証 |

> 中国本土サーバー（簡体字版「蓝色星原：旅谣」）は可能な限り自動検出の対象から除外しています。中国本土サーバー対応版は姉妹プロジェクト `蓝色星原一键优化` をご覧ください。

## 安全性について（重要）

本ゲームはカーネルレベルのアンチチート **Tencent ACE** を搭載しています。このツールキットが行うのは**システムレベルの操作のみ**で、主な機能は次のとおりです。

- 電源プランの切り替え（高パフォーマンス）
- 対応するクライアントでは、ゲーム画面が表示された後に、検出できたランチャーを終了します。
- ゲームプロセスの優先度変更（Windows 標準 API）
- 現在のユーザーの Game DVR キャプチャ設定をオフにし、書き込み後に値を確認
- Windows Defender の除外設定（毎回 450 MB のキャッシュ書き込みをリアルタイムスキャンしないようにするため）
- シェーダーキャッシュの削除 / 別ドライブへの移行（削除してもゲームが自動で再生成するため安全です）

**インジェクションやゲームファイル・メモリ・通信・セーブデータの改変は一切行いません**。アカウントに関する判断はゲーム運営元が行います。OptiScaler や ReShade などのインジェクション系ツールは、このゲーム環境では**使用しないでください**。

## フォルダ構成

```text
Start-Optimized-ja.bat
Restore-Performance-ja.bat
tools/
docs/
```

## クイックスタート

**初回セットアップの手順**

```powershell
# 1) キャッシュフォルダを別ドライブへ移行（推奨。表示された移行先を使う場合は Enter キーを押してください）
.\Start-Optimized-ja.bat Move-Cache-to-Other-Drive

# 2) ログオン時の自動修復を導入（クリーナーソフトがジャンクションを消しても復旧）
.\Start-Optimized-ja.bat Login-Healer -Install

# 3) 初回のみのシステム設定（UAC が表示されます）
.\Start-Optimized-ja.bat System-Setup

# 4) 次回からはツール一覧を開き、［1］を選んでください
.\Start-Optimized-ja.bat
```

## Start-Optimized のメニュー

```
[1] キャッシュのクリーンアップのみ（最適化なし・起動なし）
[2] キャッシュ削除 + 最適化 + ゲーム起動（おすすめ）
[3] 最適化 + ゲーム起動（キャッシュ削除なし）
[4] 最適化のみ（電源プラン切り替え、起動なし）
[5] 日本版を最適化して Foxo と一緒に起動
[0] 戻る
```

モード 2 では、キャッシュを削除し、電源プランなどを調整してからゲームを起動します。ゲーム画面が表示されたら、対象のランチャーを終了し、ゲームプロセスの優先度を「高」に変更します。ゲーム画面が表示されない場合は、ランチャーを起動したままにします。

複数のクライアントが検出された場合は、検出結果の先頭にあるクライアントを起動します。モードを指定して直接実行することもできます。

```powershell
.\Start-Optimized-ja.bat -Mode 2          # キャッシュの削除、最適化、ゲームの起動を順に実行
.\Start-Optimized-ja.bat -Mode 1 -DryRun  # 削除量のプレビューのみ
.\Start-Optimized-ja.bat -DetectOnly      # 検出結果の表示のみ
```

| 引数 | 説明 |
|---|---|
| `-Mode 1/2/3/4/5/0` | メニューをスキップして該当モードを直接実行 |
| `-DryRun` | クリーンアップをプレビューのみにする |
| `-WaitSeconds N` | ゲームプロセスを待つ最大秒数（既定 180） |
| `-Priority High/AboveNormal/Normal` | ゲームプロセスの優先度（既定 High） |
| `-KeepLauncher` | ランチャーを終了しない |
| `-ShutdownWsl` | WSL2 も終了してメモリを解放 |

日本版では、ゲームの起動時も、最適化だけを実行する場合も、ランチャーを起動したままにします。動作確認では、ランチャーを終了するとゲームも終了しました。ほかのサーバーでもランチャーを起動したままにするには、`-KeepLauncher` を指定してください。

起動前に、検出されたクライアントと起動ファイルを確認します。ランチャーの起動とゲームプロセスの検出は、それぞれ別に表示します。起動に失敗した場合は、警告を確認してモード選択画面から再操作できます。Game DVR の確認対象は現在のユーザーのレジストリ設定値です。実行中の録画が停止したかどうかは確認しません。

### 日本版で Foxo の画面翻訳を使う

64 ビット版の Python 3.12 をインストールし、[Foxo のソースコード](https://github.com/miaoyu2233/Foxo#readme)をダウンロードしてください。`requirements.txt` がある Foxo のフォルダーで PowerShell を開き、次のコマンドを実行してください。

~~~powershell
py -3.12 -m venv .venv312
.\.venv312\Scripts\python.exe -m pip install -r requirements.txt
[Environment]::SetEnvironmentVariable('AZUR_FOXO_HOME', (Get-Location).Path, 'User')
~~~

`Start-Optimized-ja.bat` を通常の権限で開き直し、**1 → 5** の順に選択してください。最適化のための UAC を許可し、日本版ランチャーでゲームを起動してください。Foxo が開いたら、アプリウィンドウ翻訳の対象に `AzurPromiliaJP` を指定し、翻訳先の言語とサービスを選択してください。オンライン翻訳では、読み取った文字が選択したサービスに送信されます。通常どおり日本版を起動する場合は、モード **3** と `-ServerKey JP` をお使いください。

## キャッシュだけを削除する

パフォーマンス設定を変更せず、ゲームも起動せずにキャッシュだけを削除するには、次のコマンドを実行してください。

```powershell
.\Start-Optimized-ja.bat Clean-Cache          # クリーンアップを実行
.\Start-Optimized-ja.bat Clean-Cache -DryRun  # プレビューのみ
```

キャッシュフォルダ（日本 `%TEMP%\YostarJP`、台湾 `%TEMP%\manju` / `%TEMP%\manjuu`、韓国 `%TEMP%\nexon\AzurPromilia*`）、ゲーム/ランチャーの起動状態、インストール済みクライアント（レジストリとディスクの走査による検出、表示のみ）を**すべて自動検出**します。通常はパスを指定する必要はありません。キャッシュの削除は安全で、ゲームが自動で再生成します。アカウントやセーブデータには影響しません。キャッシュが別ドライブに移行済み（ジャンクション）の場合、使用中の `.spcb` だけを削除し、ジャンクション、RAM キャッシュのバックアップ、クラッシュログを保持します。

## ツール一覧

ゲーム中に `Performance-Monitor.bat` を起動すると、CPU・メモリ・GPU の使用状況を約 5 分間記録します。CSV はプロジェクトのフォルダーに保存されます。

| スクリプト | 用途 | 実行タイミング |
|---|---|---|
| Start-Optimized | キャッシュ削除 + 最適化 + 起動をまとめて実行 | プレイ前 |
| Clean-Cache | キャッシュのクリーンアップのみ | 空き容量を確保したいとき |
| Optimize-Performance | 最適化のみ（起動しない） | ゲーム起動後 / 手動起動時 |
| Restore-Performance | 電源プランと優先度を戻す | プレイ後 |
| System-Setup | Defender 除外 + ゲーム DVR 無効化 | 初回のみ（管理者） |
| Performance-Diagnostics | CPU/メモリ/GPU をサンプリング | カクつき調査時 |
| Cache-Monitor | 1 回あたりの書き込み量を計測 | 問題を数値化したいとき |
| Move-Cache-to-Other-Drive | キャッシュをシステムドライブ外へ | 初回 / ジャンクション消失後 |
| Login-Healer | ログオン時にジャンクションを自動修復 | 初回のみ（導入） |

## ゲーム内設定のアドバイス（最も重要）

- **DLSS をオフ**（本作の DLSS はフレームレートの低下・断続的なカクつきの原因になります）。FSR またはネイティブ + TAA を使用してください。
- 適応解像度（動的解像度）をオフにしてください。
- フレームレート上限をモニターのリフレッシュレートに合わせて、ゲーム内の垂直同期をオフにし、ドライバ/G-Sync を使ってください。
- プレイ時間とともに重くなるのはメモリリークです。**ゲームを完全に再起動**するのが最も効果的です。

## 動作環境

- Windows 10 / 11（64 ビット）
- Windows PowerShell 5.1（標準搭載）
- スクリプトは **UTF-8（BOM 付き）** のため、PowerShell 5.1 でそのまま文字化けせず動作します
- **Windows 11 について**：Modern Standby（S0）搭載のノート PC では「高パフォーマンス」プランが非表示の場合があります。その場合、スクリプトは「究極のパフォーマンス」への切り替え、またはプランの作成（要管理者権限）を自動で試みます。それでも失敗する場合は、設定 > システム > 電源 の「電源モード」を「最適なパフォーマンス」にしてください。
- モード 2・3 と、ゲームプロセスの起動を待つ最適化ツールでは、必要に応じて管理者権限を求めます。キャッシュの削除、検出結果の表示、電源プランのみの変更では、権限の昇格は求めません。

## 設定とキャッシュの保存先を復元する

ゲームとランチャーを終了してから、`Restore-Performance-ja.bat` をダブルクリックしてください。

- **1** すべて復元（既定）
- **2** パフォーマンス設定のみ復元
- **3** キャッシュの保存先のみ復元
- **0** 終了

キャッシュの保存先を復元する場合は、表示されたジャンクションと自動修復タスクを確認し、`YES` と入力してください。移行先のキャッシュはそのまま残ります。

## よくある質問

**Q：アンチチートとの関係を教えてください。**

すべてシステムレベルの設定であり、インジェクションやゲームの改変は行いません。「安全性について」をご覧ください。

**Q：どのサーバーに対応していますか？**

日本（Yostar）、台湾（JIMI）、韓国（Nexon）です。上記の対応表をご覧ください。グローバル版は 2027 年リリース予定で、キャッシュフォルダが異なる場合は `tools/lib/Azur-Tools.psm1` の `Get-AzurCachePaths` への追記を歓迎します。

**Q：キャッシュを削除すると読み込みが遅くなりませんか？**

本作では起動時にキャッシュが再生成されます。キャッシュを残したい場合はメニューのモード 3 を使ってください。

**Q：クライアントが検出されません。**

レジストリのアンインストール情報と、各固定ディスクの `YostarGames` / `AzurPromilia` / `Nexon` フォルダを走査します。特殊な場所にインストールしている場合は、手動でゲームを起動してから `.\Start-Optimized-ja.bat Optimize-Performance` を実行してください。

**Q：C ドライブにキャッシュが戻ってしまいました。**

クリーナーソフトがジャンクションを削除した可能性があります。`.\Start-Optimized-ja.bat Move-Cache-to-Other-Drive` を再実行するか、`.\Start-Optimized-ja.bat Login-Healer -Install` でログオン時の自動修復を導入してください。

**Q：Defender の除外設定を解除するにはどうすればよいですか？**

Defender の除外設定を解除するには、管理者権限で `.\Start-Optimized-ja.bat System-Setup -Remove` を実行してください。

**Q：スクリプトの署名はどのように確認できますか？**

PowerShell スクリプトとモジュールには、自己署名証明書を使った Authenticode 署名が付いています。Windows は既定ではこの発行元を信頼しません。配布パッケージには公開証明書 [AzurPromilia-CodeSigning.cer](AzurPromilia-CodeSigning.cer) と、BAT ファイルなどのハッシュを記載した `SHA256SUMS.txt` が含まれています。

## 出典

- 動画：[BV1C714zyEs7](https://www.bilibili.com/video/BV1C714zyEs7/)、[BV1xv1Nz9Ewf](https://www.bilibili.com/video/BV1xv1Nz9Ewf)、[BV1js11zXEBd](https://www.bilibili.com/video/BV1js11zXEBd)
- [PTT：SSD への異常な読み書きの問題](https://pttweb.tw/C_Chat/M.1795713708.A.86D)（台湾 `%TEMP%\manju\AzurPromilia`、日本 `%TEMP%\YostarJP\AzurPromiliaJP`）
- [PTT 返信：日本/台湾のフォルダの違い](https://pttweb.tw/C_Chat/M.1795714607.A.276)
- [AAYYY：PC 版のカクつき対処（台湾 manjuu フォルダの肥大化）](https://www.aayyy.net/藍色星原-旅謠/藍色星原-旅謠-pc-掉幀卡頓怎麼辦-配置需求-ssd-讀寫與常見問題排查一次看/)
- [NGA：中国本土以外は起動ごとにシェーダーキャッシュ再生成](https://ngabbs.com/read.php?tid=47993201)
- [NGA：PC 版プレイヤーは全員 C ドライブの確認を](https://ngabbs.com/read.php?tid=47997774)
- [TapTap：ディスクを削るバグ](https://www.taptap.cn/moment/875401334814149512)
- [MMORPGBR：グローバル版は 2027 年予定。Yostar(日)/Nexon(韓)/JIMI(台)/Manjuu(中)](https://mmorpgbr.com.br/azur-promilia-ganha-data-de-lancamento-para-novembro-mas-versao-global-ficara-para-2027/)
- [Gameple：韓国版の事前ダウンロード情報](https://www.gameple.co.kr/news/articleView.html?idxno=217064)

## ライセンス

**コード**（`.ps1` / `.psm1` / `.bat`）は [PolyForm Noncommercial License 1.0.0](LICENSE-PolyForm-Noncommercial-1.0.0.md) に基づき、非商用目的でご利用いただけます。**ドキュメント**（README、リリースノートなど）には [CC BY-SA 4.0](LICENSE) が適用されます。
