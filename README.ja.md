# Shoginet

[![lishogi.org](https://img.shields.io/badge/☗_lishogi.org-Play_shogi-black)](https://lishogi.org)
[![en](https://img.shields.io/badge/lang-en-blue.svg)](https://github.com/WandererXII/shoginet/blob/main/README.md)

自動翻訳:

**[Lishogi.org](https://lishogi.org) のための分散ネットワーク**

## インストール

```console
git clone https://github.com/WandererXII/shoginet.git
cd shoginet
npm install
```

**注意:** Shoginetを実行する**前に**、エンジンを入手してインストールする必要があります：

* **Linux x86-64（SSE4.2 または AVX2）- ソースから:** `npm run build-engines`（または `./scripts/yaneuraou.sh` と `./scripts/fairy.sh`）を実行してください。C++ コンパイラ（NAGISA には `g++`）、GNU Make、Python 3、`curl`、`tar`、Git が必要です。NAGISA のビルドスクリプトは評価ファイルもインストールします。
* **ビルド済みバイナリ:** お使いの OS と CPU に合ったバイナリを `engines/` に配置してください。
  - NAGISA V4 - [keinoda/YaneuraOu のリリース](https://github.com/keinoda/YaneuraOu/releases/tag/nagisa-v4)。評価ファイルは同じリリースのものを使用してください。POSIX シェルで `./scripts/eval.sh` を実行するか、展開したリリースの `eval/` から `nn.bin`、`progress.bin`、`eval_options.txt` を Shoginet の `eval/` にコピーしてください。
  - Fairy Stockfish - [Fairy Stockfish 公式サイト](https://fairy-stockfish.github.io/download/) から、largeboard (all variants) バージョンをダウンロードしてください。

新規チェックアウトには評価ファイルが含まれません。`nn.bin` だけで約 172 MiB あり、GitHub のファイルサイズ上限を超えます。NAGISA のスクリプトは GitHub の `keinoda/YaneuraOu` リリースからダウンロードするため、オフライン環境には同じリリースのバイナリと評価ファイルを手動で転送してください。ソースからビルドする場合は、チェックアウト先に約 1 GiB の空き容量を確保し、インストールは同時に実行しないでください。

やねうら王からアップグレードする場合は、更新を取得する前に Shoginet を停止してください。更新で、これまで Git で管理されていた `eval/nn.bin` が削除されます。NAGISA をインストールし、古い評価ファイルが残っていれば同じリリースの評価ファイルに置き換えてください。再起動する前に、`config/local.json` でエンジンのパスを上書きしている場合は更新してください（Windows では `./engines/NAGISA_V4.exe` など）。

## 設定 (Configuration)

設定は `config` ディレクトリに保存されています。独自のオーバーライド設定は `local.json` に記述してください。

最も重要なのは、エンジンへのパスが正しく設定されているか確認することです。デフォルトでは `engines` ディレクトリを探します。やねうら王 (YaneuraOu) の設定枠では _NAGISA V4_ (`./engines/NAGISA_V4`) を使用し、_Fairy Stockfish_ のデフォルト名は `fairy-stockfish` です。

## 使い方

特にエンジンが正しく動作するか確認するために、**最初にテストを実行してください**：

```console
npm run test
```

テストが正常にパスした場合、以下を実行してShoginetを直接起動できます：

```console
npm run start
```

通常、Shoginetはプロセスマネージャーを使用して実行することになるでしょう。systemd (Linux) と統合する場合は以下のようにします：

```console
node ./scripts/systemd.js | sudo tee /etc/systemd/system/shoginet.service > /dev/null
sudo systemctl daemon-reload
sudo systemctl start shoginet
```

## Shoginet のワークフロー

1. **開始!**
   - Shoginetが起動し、サーバーから設定を取得します。この設定により、指し手生成、検討（解析）、詰将棋の検証のためのパラメータがセットされます。

2. **タスクの要求**
   - Shoginet -> Lishogi: 「仕事をください！」

3. **タスクの受信**
   - Lishogi -> Shoginet: 「解析すべき対局はこちらです」
   - タスクの内容は、_検討_、_指し手生成_、あるいは _詰将棋の検証_ の場合があります。キューが空の場合は何もしません。

4. **タスクの処理**
   - Shoginetが対局を解析中...
   - これにはCPUを使用します。

5. **結果の送信**
   - Shoginet -> Lishogi: 「解析結果はこちらです」

6. **繰り返し**
   - Lishogi -> Shoginet: 「ありがとう、次の仕事です :)」
   - これを繰り返します。

7. **停止**
   - CPUパワーが必要になったらShoginetを停止します。Shoginetは進行中の作業を完了してから終了しようとします。もし即座に中断したい場合は、もう一度 CTRL^C を押してください。