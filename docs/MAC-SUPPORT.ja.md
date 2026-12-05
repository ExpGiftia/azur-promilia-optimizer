# Mac での動作状況とテストへのご協力のお願い

[English](MAC-SUPPORT.md) · [日本語](MAC-SUPPORT.ja.md) · [繁體中文](MAC-SUPPORT.zh-TW.md) · [简体中文](MAC-SUPPORT.zh-CN.md)

このプレビュー版では、Intel Mac に Boot Camp でインストールした Windows 10 で、各地域の公式ランチャーがログイン画面まで進むかを確認しています。お使いの機種での動作はまだ確認できていません。最適化ツール本体は、Windows 用の安定版をご利用ください。

Apple シリコン搭載機では Boot Camp を利用できません。これまでの検証では、ARM 環境で ACE のエラー `1-1811-0` が表示され、Rosetta 2 を使用した場合もゲームの起動には至りませんでした。

## テストと記録の手順

1. Boot Camp の Windows 10 で、対象地域の公式ランチャーからゲームを起動してください。ログイン画面に到達できたか、エラーが出た場合は最初に表示されたメッセージと時刻をお控えください。
2. ZIP ファイルを展開し、[収集スクリプト](bootcamp-capture.ps1)のあるフォルダーで PowerShell を開いて、以下のコマンドを実行してください。10 分間、5 秒間隔でプロセスの状態を記録します。

   ```powershell
   powershell -File .\bootcamp-capture.ps1 -WatchMinutes 10
   ```

3. 結果はデスクトップの `promilia-bootcamp-<日時>` に保存されます。画面も記録する場合に限り、コマンドの末尾に `-Screenshot` を追加してください。

## ご報告いただきたい情報

このリポジトリの Issues に、ゲームの対象地域、Mac の機種、CPU、GPU、ビデオメモリとメインメモリの容量、macOS のバージョン、Windows のビルド番号（`winver`）、GPU ドライバーのバージョン、起動結果をお知らせください。該当するログやエラー画面を添付する際は、ユーザー名、個人用フォルダーのパス、画面に映り込んだ個人情報をご確認ください。
