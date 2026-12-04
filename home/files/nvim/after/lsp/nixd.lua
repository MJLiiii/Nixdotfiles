-- Merged on top of nvim-lspconfig's lsp/nixd.lua. nixd itself is installed system-wide by
-- modules/shared/packages.nix in ~/Nixdotfiles. Pointing it at that flake gives completion and
-- hover docs for this machine's NixOS / nix-darwin and Home Manager options, evaluated from the
-- same pinned nixpkgs the rebuild uses.
local flake = vim.fn.expand("~/Nixdotfiles")
local get_flake = ('(builtins.getFlake "%s")'):format(flake)
local is_mac = vim.uv.os_uname().sysname == "Darwin"

local options = {}
if vim.uv.fs_stat(flake .. "/flake.nix") then
	if is_mac then
		options.darwin = { expr = get_flake .. ".darwinConfigurations.macbook.options" }
		options.home_manager = {
			expr = get_flake .. ".darwinConfigurations.macbook.options.home-manager.users.type.getSubOptions []",
		}
	else
		options.nixos = { expr = get_flake .. ".nixosConfigurations.ms02.options" }
		options.home_manager = {
			expr = get_flake .. ".nixosConfigurations.ms02.options.home-manager.users.type.getSubOptions []",
		}
	end
end

return {
	settings = {
		nixd = {
			nixpkgs = { expr = ("import %s.inputs.%s { }"):format(get_flake, is_mac and "nixpkgs-darwin" or "nixpkgs") },
			formatting = { command = { "nixfmt" } },
			options = options,
		},
	},
}
