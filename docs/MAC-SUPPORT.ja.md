# Mac での動作状況とテストへのご協力のお願い

[English](MAC-SUPPORT.md) · [日本語](MAC-SUPPORT.ja.md) · [繁體中文](MAC-SUPPORT.zh-TW.md) · [简体中文](MAC-SUPPORT.zh-CN.md)

Mac 版ツールは Apple M シリーズに対応しています。M4 以降のモデルをおすすめします。日本版の設定については、[Mac v1.1.0 の使い方](../tools/mac-test-kit/README.ja.md)をご覧ください。M4 では 4 通りの描画設定で単体テストに成功しました。ゲームへのログインやプレイはまだ確認できていません。[動作環境と検証結果](MAC-v1.1.0-mac.ja.md)

## これまでの Boot Camp と CrossOver の検証記録

以前のプレビュー版では、Intel Mac に Boot Camp で Windows 10 をインストールし、各地域の公式ランチャーからログイン画面まで進めるかどうかの確認をお願いしていました。

Apple シリコン搭載機では Boot Camp を利用できません。これまでの検証では、ARM 環境で ACE のエラー `1-1811-0` が表示され、Rosetta 2 を使用した場合もゲームの起動には至りませんでした。

2026-12-05 にサードパーティ製パッチ適用版 CrossOver を追試しました。ACE のアーキテクチャ検査は通過し（`1-1811-0` は出ません）、ゲームプロセスが起動して Unity と SDK の初期化も完了しましたが、画面は 20 分以上真っ黒のまま、CPU 使用率は 30～34 % で推移し、Vulkan インスタンスは破棄され、ログイン画面には到達しませんでした。この構成は不安定なため、おすすめできません。詳細は[実験記録](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/v1.1.0-mac/docs/MAC-WINE-2026-12-05.md)をご覧ください。

## テストと記録の手順

1. Boot Camp の Windows 10 で、対象地域の公式ランチャーからゲームを起動してください。ログイン画面に到達できたか、エラーが出た場合は最初に表示されたメッセージと時刻をお控えください。
2. ZIP ファイルを展開し、[収集スクリプト](bootcamp-capture.ps1)のあるフォルダーで PowerShell を開いて、以下のコマンドを実行してください。10 分間、5 秒間隔でプロセスの状態を記録します。

   ```powershell
   powershell -File .\bootcamp-capture.ps1 -WatchMinutes 10
   ```

3. 結果はデスクトップの `promilia-bootcamp-<日時>` に保存されます。画面も記録する場合に限り、コマンドの末尾に `-Screenshot` を追加してください。

## ご報告いただきたい情報

このリポジトリの Issues に、ゲームの対象地域、Mac の機種、CPU、GPU、ビデオメモリとメインメモリの容量、macOS のバージョン、Windows のビルド番号（`winver`）、GPU ドライバーのバージョン、起動結果をお知らせください。該当するログやエラー画面を添付する際は、ユーザー名、個人用フォルダーのパス、画面に映り込んだ個人情報をご確認ください。
