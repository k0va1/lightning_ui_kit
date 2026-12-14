# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

LightningUiKit is a Ruby gem that provides UI components for Rails applications. It's built on top of ViewComponent and uses Tailwind CSS for styling with Stimulus controllers for interactive behavior.

## Architecture

- **Component System**: Based on ViewComponent with a base class `LightningUiKit::BaseComponent` that includes TailwindMerge for CSS class management and HeroiconHelper for icons
- **Frontend Assets**: Uses esbuild for JavaScript bundling and Tailwind CSS for styling
- **Rails Engine**: Packaged as a Rails engine with isolated namespace `LightningUiKit`
- **Development Environment**: Includes Lookbook for component previews and documentation

### Key Directories

- `app/components/lightning_ui_kit/` - ViewComponent classes and templates
- `app/javascript/lightning_ui_kit/controllers/` - Stimulus controllers
- `app/assets/stylesheets/` - Tailwind CSS entry point
- `lib/lightning_ui_kit/` - Gem configuration and Rails engine
- `lookbook/` - Standalone Rails app for component previews

## Common Development Commands

### Setup
```bash
make install          # Install Ruby and npm dependencies
```

### Development
```bash
make start            # Start development server with asset watching
make docs             # Start Lookbook component preview server
```

### Asset Building
```bash
npm run dev:build:css   # Watch and build Tailwind CSS
npm run dev:build:js    # Build JavaScript with esbuild
make build             # Build production assets
```

### Testing and Code Quality
```bash
make test             # Run tests
make lint-fix         # Fix Ruby style issues with StandardRB
```

### Release Process
```bash
make release [version]  # Build assets, commit, tag, and release gem
```

## Component Development

### Component Structure
- Each component extends `LightningUiKit::BaseComponent`
- Templates use `.html.erb` extension
- Interactive components include corresponding Stimulus controllers
- Preview files in `lookbook/app/previews/` for documentation

### Styling Conventions
- Uses Tailwind CSS classes exclusively
- **CRITICAL**: Always prefix Tailwind classes with `lui:` (e.g., `lui:px-4`, `lui:text-foreground`, `lui:underline`)
- **CRITICAL**: Use semantic design tokens for all colors (e.g., `lui:bg-surface`, `lui:text-foreground`, `lui:border-border`) — never hardcode Tailwind colors like `lui:bg-zinc-900` or `lui:text-red-600`
- Semantic tokens are defined as CSS custom properties (`--lui-theme-*`) in `app/assets/stylesheets/lightning_ui_kit/themes.css`
- TailwindMerge handles class conflicts and duplicates via `merge_classes()` helper
- Themes: light (default via `:root`) and dark (`lui-theme-dark` class). Custom themes via CSS variable overrides
- Layout uses `surface-page` token for page background and `lui-page-gradient` CSS class for theme-aware radial gradient overlays
- Sidebar uses frosted glass effect via `backdrop-blur` and `backdrop-saturate` on the translucent `surface-aside` background
- **Focus**: every focusable element needs a visible indicator. Use `FOCUS_RING` (defined on `BaseComponent`) instead of hand-rolled `focus:` outlines
- **Variant order**: the `lui:` prefix always comes first: `lui:[&::-webkit-slider-thumb]:size-4`, never `[&::-webkit-slider-thumb]:lui:size-4`, which silently produces no CSS
- **Motion**: `application.css` turns off kit transitions and animations under `prefers-reduced-motion`. Gate decorative loops with `lui:motion-safe:`, and mark motion that carries meaning (spinners) with `data-lui-motion="essential"`
- **Contrast**: `foreground-muted` is the lowest-contrast text token; `foreground-faint` is for icons and decoration only. Form-control outlines use `border-input`

### JavaScript Architecture
- Stimulus controllers in `app/javascript/lightning_ui_kit/controllers/`
- Uses Floating UI library for positioning (tooltips, dropdowns)
- Entry point: `app/javascript/lightning_ui_kit/index.js`

### Documentation Maintenance
- **IMPORTANT**: When adding or removing components/features, always update `llms.txt` to keep LLM documentation in sync
- **IMPORTANT**: Don't forget to update README.md and Lookbook previews for new components
- **IMPORTANT**: Dont't forget to update lookbook/test/components/docs/*.md files for project documentation

## Dependencies

### Core Dependencies
- Rails 8.0+
- ViewComponent
- TailwindMerge
- Heroicons

### Development Dependencies
- StandardRB for Ruby linting
- Minitest for testing
- Lookbook for component previews
- esbuild for JavaScript bundling
