## v2.2.7

> Windows x64 向けの GUI 正式版です。ダウンロードした ZIP のハッシュを SHA256SUMS.txt と照合してください。実際のゲームでの動作は未確認です。安定版と復元用ファイルを残し、新しいフォルダーに展開してください。GitHub からの手動ダウンロードのみで、BAT ツールは含まれません。

[English](RELEASE-NOTES.md) · **日本語** · [繁體中文](RELEASE-NOTES.zh-TW.md) · [简体中文](RELEASE-NOTES.zh-CN.md)

最適化に失敗した際に起動のみを選ぶと、今回の変更を元に戻してからゲームのプロセスを確認します。互換モードでは公式ランチャーの起動も確認対象です。

GUI は変更前の Game DVR キャプチャ設定を保存します。次回以降もパフォーマンス設定の復元時に元の値に戻し、元の値が存在しなかった場合は追加した値を削除します。手動でゼロ以外に変更した値は保持します。旧版で記録されなかった値は復元できません。

### [Windows x64 v2.2.7](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/tag/v2.2.7) · [SHA-256](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/SHA256SUMS.txt)

| 表示言語 | 最適化ツールのみ | 同梱版 · Optimizer + Foxo v0.6.2 |
| --- | --- | --- |
| English | [GUI · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-en.zip) | [Full · en](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-en.zip) |
| 日本語 | [GUI · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-ja.zip) | [Full · ja](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-ja.zip) |
| 繁體中文 | [GUI · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Windows-x64-v2.2.7-zh-TW.zip) | [Full · zh-TW](https://github.com/ExpGiftia/azur-promilia-optimizer/releases/download/v2.2.7/AzurPromilia-INT-Optimizer-Foxo-Full-v2.2.7-zh-TW.zip) |

いずれかの ZIP を新しいフォルダーに展開し、`Optimizer.exe` を起動します。同梱版には日本語を簡体字中国語に翻訳する Foxo v0.6.2 が含まれます。「画面翻訳」を選ぶか、`Foxo/Foxo.exe` を起動してください。どちらにも BAT スクリプトは含まれません。

Foxo 単体 v0.6.2 · [ポータブル版](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo-OCR-JP-win-x64-v0.6.2.zip) · [更新用 EXE](https://github.com/ExpGiftia/Foxo/releases/download/v0.6.2/Foxo.exe)
