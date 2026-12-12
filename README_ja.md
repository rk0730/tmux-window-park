# tmux-window-park

[English](README.md)

実行中の tmux ウィンドウをタブ一覧から一時的に外し、必要になったら現在のセッションに戻せます。退避中もウィンドウ内のペインはそのまま残り、そこで実行しているプロセスは同じ tmux サーバー上で動き続けます。

## インストール

tmux 3.2 以上が必要です。tmux サーバーの `PATH` から `fzf` を実行できるようにしてください。

[TPM](https://github.com/tmux-plugins/tpm) を使う場合は、tmux の設定ファイルで TPM を初期化する行より前に次の設定を追加し、`prefix + I` でインストールします。

```tmux
set -g @plugin 'rk0730/tmux-window-park'
```

## 使い方

- `prefix + h` で現在のウィンドウを退避します。セッションの最後の1つは退避できません。
- `prefix + H` で退避中のウィンドウを `fzf` で一覧表示します。一覧には、ウィンドウ名と、アクティブなペインの作業ディレクトリとコマンドが表示されます。Enter で選んだウィンドウを現在のセッションに戻し、Esc でキャンセルします。

退避先のセッションは `tmux list-sessions` に表示されます。このセッションを終了すると、退避中のウィンドウも閉じます。tmux サーバーを停止すると、そこで動いているプロセスも終了します。復帰したウィンドウには、現在のセッションの空いているウィンドウ番号が割り当てられます。

## 設定

プラグインを読み込む前に以下の設定を記述し、tmux の設定を再読み込みするとtmux-window-parkの設定ができます。キーを省略すると、`prefix` テーブルで空いている場合に `h` と `H` を使います。ショートカットを無効にするには、対応する設定値を `none` にします。

```tmux
set -g @window-park-key 'M-h'
set -g @window-unpark-key 'M-H'
set -g @window-park-session '__tmux_window_park'
set -g @window-park-renumber 'on'
```

退避先の既定値は `__tmux_window_park` です。名前を変える場合は、通常のセッションで使っていない名前を指定してください。すでに退避先のセッションがある場合は、`tmux rename-session` で名前を変更し、設定値も新しい名前に合わせてください。

`@window-park-renumber` の既定値は `off` で、退避しても残りのウィンドウ番号はそのままです。`on` にすると、退避後に移動元セッションに残ったウィンドウの番号を順番に振り直します。
