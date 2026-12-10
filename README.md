# dotfiles

Personal config files, managed with GNU Stow.

## Setup

Copy `.env.example` to `.env` and fill in your values before you run any recipe.

## Usage

- Apply everything: `just all`
- Apply one package: `just shell`, `just email`, etc. (see `just --list`)
- Force apply a package (or all): `just force email`, `just force all`
- Remove all links: `just unstow`

## Generated files

Some files are rendered from templates using `.env`.

- `just render-email`: email configs
- `just render-git`: git identity

Each package has its own `.gitignore` for its generated files.
