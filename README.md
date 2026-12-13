# Shoginet

[![lishogi.org](https://img.shields.io/badge/☗_lishogi.org-Play_shogi-black)](https://lishogi.org)
[![ja](https://img.shields.io/badge/lang-ja-white.svg)](https://github.com/WandererXII/shoginet/blob/main/README.ja.md)

**Distributed network for [Lishogi.org](https://lishogi.org)**

## Installation

```console
git clone https://github.com/WandererXII/shoginet.git
cd shoginet
npm install
```

**Note:** You must obtain and install engines **before** running Shoginet:

* **Linux x86-64 (SSE4.2 or AVX2) - from source:** Run `npm run build-engines` (or `./scripts/yaneuraou.sh` and `./scripts/fairy.sh`). Install a C++ compiler (`g++` for NAGISA), GNU Make, Python 3, `curl`, `tar`, and Git. The NAGISA script builds the matching executable from the release source and installs its evaluation files.
* **Prebuilt binaries:** Choose binaries for your OS and CPU and place them in `engines/`.
  - NAGISA V4 - [keinoda/YaneuraOu releases](https://github.com/keinoda/YaneuraOu/releases/tag/nagisa-v4). Use the evaluation files from the same release: run `./scripts/eval.sh` in a POSIX shell, or copy `nn.bin`, `progress.bin`, and `eval_options.txt` from the unpacked release's `eval/` into Shoginet's `eval/`.
  - Fairy Stockfish - [Fairy Stockfish website](https://fairy-stockfish.github.io/download/), download the largeboard (all variants) version.

A fresh checkout does not include evaluation files: `nn.bin` alone is about 172 MiB, over GitHub's per-file limit. The NAGISA scripts download from the `keinoda/YaneuraOu` GitHub release; for an offline host, transfer the matching binary and evaluation files yourself. Allow about 1 GiB of free space in the checkout for the source build, and run only one installer at a time.

When upgrading from YaneuraOu, stop Shoginet before pulling the update: the previously tracked `eval/nn.bin` is removed. Install NAGISA and replace any remaining old evaluation files with the matching release files. Before restarting, update any engine path override in `config/local.json` (e.g. `./engines/NAGISA_V4.exe` on Windows).

## Configuration

Configuration is stored in `config` directory. Write your own overrides to `local.json`.

Most importantly you want to make sure that engine path is correctly set. By default we look into `engines` directory. The YaneuraOu slot runs _NAGISA V4_ (`./engines/NAGISA_V4`), and _Fairy Stockfish_ keeps its default name `fairy-stockfish`.

## Usage

**Run tests first** to make sure everything works, especially the engines:

```console
npm run test
```

If tests pass successfully, you can start Shoginet directly by running:

```console
npm run start
```

You will probably want to run Shoginet with a process manager. For systemd (Linux) integration:

```console
node ./scripts/systemd.js | sudo tee /etc/systemd/system/shoginet.service > /dev/null
sudo systemctl daemon-reload
sudo systemctl start shoginet
```

## Shoginet workflow

1. **Start!**
   - Shoginet is initiated and fetches config from the server. The config sets parameters for move generation, analysis and puzzle verification.

2. **Request work**
   - Shoginet -> Lishogi: "Give me work!"

3. **Receive work**
   - Lishogi -> Shoginet: "Here's a game to analyse"
   - The work could be _analysis_, _move generation_ or _puzle verification_. Or nothing, if the queue is empty.

4. **Process work**
   - Shoginet is analyzing the game...
   - This consumes CPU

5. **Submit Results**
   - Shoginet -> Lishogi: "Here are the analysis result"

6. **Repeat**
   - Lishogi -> Shoginet: "Thanks, here's more work :)"
   - Rinse & repeat

7. **Stop**
   - Stop Shoginet when you need CPU power. Shoginet will try to finish the work in progress and only then exit, if you wish to abort immediately press CTRL^C again.
