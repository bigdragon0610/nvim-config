-- Rust 用 LSP 設定（rust-analyzer）。
-- 事前に `rustup component add rust-analyzer rust-src` が必要。
-- cmd / filetypes / root_dir などの既定値は nvim-lspconfig が提供する。
-- 上書きしたい項目だけここに書く。
return {
  settings = {
    ['rust-analyzer'] = {
      -- 保存時のチェックを cargo check ではなく clippy にする
      check = { command = 'clippy' },
      -- 未インポートの項目も補完候補に出し、確定時に use を自動挿入する
      completion = {
        autoimport = { enable = true },
        callable = { snippets = 'fill_arguments' },
      },
    },
  },
}
