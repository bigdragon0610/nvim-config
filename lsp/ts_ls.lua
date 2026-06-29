-- Node/TypeScript 用 LSP 設定（typescript-language-server）。
-- 事前に `npm i -g typescript typescript-language-server` が必要。
-- cmd / filetypes / root_dir などの既定値は nvim-lspconfig が提供する。
-- nvim-lspconfig の ts_ls は Deno プロジェクト(deno.json* / deno.lock)を検出すると
-- 起動を中止するため、denols と二重に起動しない。
-- 上書きしたい項目があればこのテーブルに追加する。
return {}
