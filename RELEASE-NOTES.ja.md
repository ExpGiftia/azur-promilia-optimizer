## アズールプロミリア 日本版 · Mac v1.1.0

[アズールプロミリア 日本版 · Mac v1.1.0](docs/MAC-v1.1.0-mac.ja.md) · [Mac 版をダウンロード](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v1.1.0-mac) · [Windows 版はこちら](https://github.com/ExpGiftia/azur-promilia-optimizer/blob/main/RELEASE-NOTES.ja.md)

> Mac 版ツールは Apple M シリーズに対応しています。M4 以降のモデルをおすすめします。日本版の設定については、[Mac v1.1.0 の使い方](tools/mac-test-kit/README.ja.md)をご覧ください。M4 では 4 通りの描画設定で単体テストに成功しました。ゲームへのログインやプレイはまだ確認できていません。[動作環境と検証結果](docs/MAC-v1.1.0-mac.ja.md)

<details><summary>以前の資料（Windows v2.2.3）</summary>

## v2.2.3

日本版のゲームが見つかっても、公式ランチャーを検出または起動できない場合がある問題を修正しました。

> **Windows の既定設定では、発行元が信頼されていないと表示される場合があります。** このリリースは自己署名証明書を使用し、Windows の信頼設定を変更しません。手動でインポートする前に証明書をご確認ください。 [証明書の確認方法](docs/SIGNING.ja.md)

[English](RELEASE-NOTES.md) · [日本語](RELEASE-NOTES.ja.md) · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

## 主な変更点

- ゲームと公式ランチャーが同じ親フォルダー内に別々にインストールされている場合や、Windows にインストール先が登録されていない場合でも、公式ランチャーを検出できるようになりました。
- 公式ランチャーの起動に管理者権限が必要な場合は、Windows の確認画面が表示されます。キャンセルするとオプティマイザーに戻ります。ゲーム本体のみがある場合も、直接起動の対象として検出できます。
- 韓国版の起動スクリプトでは、選択したゲームの実行ファイルと同じフォルダーにある NexonLauncher.exe も確認するようになりました。

## 使い方

日本語版の ZIP を書き込み可能なフォルダーに展開し、`Optimizer.exe` を起動してください。不具合をご報告いただく際は、「実行ログ」右上のメニューからログを書き出し、ご利用のサーバー、再現手順、エラーコードをお知らせください。ログを添付する前に、個人用フォルダーのパスが含まれていないかご確認ください。

[操作ガイド · v2.0.0](docs/GUI-v2.0.0.ja.md)

</details>
