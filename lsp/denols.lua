-- Deno 用 LSP 設定。
-- cmd / filetypes / root_dir などの既定値は nvim-lspconfig が提供する。
-- nvim-lspconfig の denols は deno.json / deno.jsonc / deno.lock を検出して
-- Deno プロジェクトのときだけ起動する（ts_ls との競合は標準で処理される）。
-- 上書きしたい項目があればこのテーブルに追加する。
return {}
