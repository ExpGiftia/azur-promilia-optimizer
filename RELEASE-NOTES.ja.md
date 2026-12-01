# Azur Promilia PC 最適化ツール（国際サーバー版）

> **Windows の既定の設定では、発行元が信頼されていないと表示される場合があります。** 自己署名証明書は既定では信頼されません。本ツールは Windows の証明書の信頼設定を変更しません。
>
> ご自身の Windows ユーザーアカウントでこの署名を信頼する場合は、証明書の SHA-256 を照合してから、必要に応じて手動でインポートしてください。 [自己署名証明書の確認と信頼設定](docs/SIGNING.ja.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

日本版では、ゲームの起動時も最適化のみを実行する場合も、ランチャーを起動したままにします。動作確認では、ランチャーを終了するとゲームも終了しました。

## このバージョンの変更点

- `Start-Optimized.bat` をダブルクリックし、ツール一覧で **1** を選ぶとモード選択画面が開きます。
- キャッシュの削除や最適化が終わると、モード選択画面に戻ります。**0** を選ぶと前の画面に戻ります。
- `Restore-Performance.bat` から電源プラン、ゲームプロセスの優先度、キャッシュの保存先を復元できます。

## 使い方

ZIP ファイルを展開し、`Start-Optimized.bat` を起動してください。モード選択画面で **1** を選ぶとキャッシュの削除のみ、**2** を選ぶと削除・最適化・ゲームの起動を順に行います。

## 対応サーバー

- **日本（Yostar）** 実機で検証済み
- **台湾（JIMI）** コミュニティから報告された 2 種類のキャッシュフォルダーに対応
- **韓国（Nexon）** キャッシュフォルダーを自動検出。実機での動作は未確認です。

Windows 10 または 11 と Windows PowerShell 5.1 が必要です。詳しくは [日本語 README](README.ja.md) をご覧ください。

- ライセンス：コードは [PolyForm Noncommercial 1.0.0](LICENSE-PolyForm-Noncommercial-1.0.0.md)、ドキュメントは [CC BY-SA 4.0](LICENSE)。

v1.0.1 では、英語版・日本語版・繁体字中国語版を個別に配布しています。それぞれ ZIP 形式と 7z 形式からお選びいただけます。 [v1.0.1 Release](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.0.1)
