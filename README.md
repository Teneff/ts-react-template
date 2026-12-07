# ts-react-template

Template for a single-page app using TypeScript and React.

- **Framework:** React 19, built and served in development by [Vite](https://vite.dev) 8
- **Testing:** [Vitest](https://vitest.dev) + [React Testing Library](https://testing-library.com/docs/react-testing-library/intro/) in jsdom
- **Validation:** [zod](https://zod.dev)
- **Tooling:** Node.js 24, pnpm, TypeScript 7 (native compiler), ESLint via [`@teneff/eslint-config`](https://github.com/Teneff/eslint-config) (typescript-eslint strict type-checked rules, React, Vitest, JSON, Markdown and YAML), Prettier (with import and `package.json` sorting)
- **Ops:** multi-stage Docker image serving the build with nginx, GitHub Actions CI, Dependabot

## Getting started

```sh
corepack enable          # uses the pnpm version pinned in package.json
pnpm install
pnpm start
```

## Scripts

| Script              | Description                                                            |
| ------------------- | ---------------------------------------------------------------------- |
| `pnpm start`        | Start the Vite dev server with hot module replacement                  |
| `pnpm build`        | Type-check, then build the app into `dist/`                            |
| `pnpm preview`      | Serve the `dist/` build locally                                        |
| `pnpm typecheck`    | Type-check sources, tests and config files                             |
| `pnpm lint`         | Lint and check formatting of TS, JSON and Markdown (`lint:fix` to fix) |
| `pnpm test`         | Run tests once (`test:watch`, `test:coverage`)                         |
| `pnpm check`        | typecheck + lint + tests                                               |
| `pnpm docker:build` | Build the Docker image                                                 |
| `pnpm docker:run`   | Run the Docker image on port 8080                                      |

CI ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) runs the same steps as `pnpm check`, with coverage, then `pnpm build`, and builds the Docker image.

## Project layout

```text
src/
  main.tsx           entry point: mounts <App /> into #root
  App.tsx            root component
  *.test.tsx         tests, colocated with sources
  test/setup.ts      Vitest setup: jest-dom matchers, cleanup after each test
  assets/            images and SVGs imported from components
public/              files served as-is at the site root
docker/nginx.conf    nginx config for the Docker image
```

### TypeScript projects

[`tsconfig.json`](tsconfig.json) references two projects:

- [`tsconfig.app.json`](tsconfig.app.json) — the app in `src/` (browser and DOM types, `vite/client`)
- [`tsconfig.node.json`](tsconfig.node.json) — the tooling config files (`vite.config.ts`, `vitest.config.ts`); add new root-level `*.config.ts` files to its `include`

Both use `erasableSyntaxOnly` (no `enum`, `namespace` or constructor parameter properties) and `verbatimModuleSyntax`: import local files with their extension (`import App from './App.tsx'`) and use `import type` for type-only imports.

### Two TypeScript versions

`pnpm typecheck` and `pnpm build` run `tsc` from **TypeScript 7** (the native compiler), installed under the `@typescript/native` alias. The `typescript` package is **TypeScript 6** (`@typescript/typescript6`), kept only because typescript-eslint imports the classic JavaScript compiler API, which TypeScript 7.0 doesn't ship. This is the side-by-side setup [recommended by the TypeScript team](https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/). [`pnpm-workspace.yaml`](pnpm-workspace.yaml) allows typescript-eslint's optional `@typescript/native` peer (which asks for 7.1+) to be 7.0. Once typescript-eslint supports TypeScript 7, the TypeScript 6 package can go.

In VS Code, the recommended **TypeScript (Native Preview)** extension (`TypeScriptTeam.native-preview`) makes the editor use TypeScript 7 as well.

## Testing

Tests use Vitest with React Testing Library in jsdom. [`vitest.config.ts`](vitest.config.ts) extends [`vite.config.ts`](vite.config.ts), so tests run with the same plugins as the app. Import test functions from `vitest` explicitly (globals are off), query elements by role, and drive interactions with `userEvent`. See [`src/App.test.tsx`](src/App.test.tsx) for an example.

## Code style

[`eslint.config.js`](eslint.config.js) uses the `react` config from [`@teneff/eslint-config`](https://github.com/Teneff/eslint-config), shared with the other Teneff templates. Add project-specific rules as config objects after it. [`.prettierrc`](.prettierrc) is a copy of the package's `prettierrc.json`.

[Prettier](.prettierrc) formats code with single quotes, no semicolons, trailing commas, 100-character lines and LF line endings, and sorts imports (built-ins, packages, then relative imports) and `package.json` keys. Side-effect imports such as `import './App.css'` are never reordered, because CSS order matters.

Prettier runs inside ESLint through [`eslint-plugin-prettier`](https://github.com/prettier/eslint-plugin-prettier): formatting differences are reported by `pnpm lint` and fixed by `pnpm lint:fix`. ESLint covers TS, JS, JSON, Markdown and YAML; CSS and HTML files are formatted by the Prettier editor extension on save.

The [VS Code settings](.vscode/settings.json) are committed: ESLint fixes, including formatting, are applied on save, and Prettier formats the other files. The recommended extensions are listed in [`.vscode/extensions.json`](.vscode/extensions.json).

## Dependencies

- **pnpm 11** is pinned by `packageManager`. It rejects packages published less than a day ago, so a fresh release may fail to install for a few hours. Our own `@teneff/*` packages are exempt ([`pnpm-workspace.yaml`](pnpm-workspace.yaml)).
- **`@types/node`** follows the Node version in [`.nvmrc`](.nvmrc) (24), so `pnpm outdated` always lists it.
- **`@vitejs/devtools*`** stay within the range the installed Vite version supports as a peer. Check `pnpm peers check` before upgrading them.

## Docker

The [`Dockerfile`](Dockerfile) is multi-stage: it builds the app with Node 24 and pnpm, then ships only `dist/` on [`nginxinc/nginx-unprivileged`](https://hub.docker.com/r/nginxinc/nginx-unprivileged), running as a non-root user on port 8080 with a `HEALTHCHECK`.

[`docker/nginx.conf`](docker/nginx.conf):

- serves `index.html` for unknown paths, so client-side routing works
- caches the fingerprinted files under `/assets/` for a year
- marks everything else `no-cache`, so new deployments are picked up immediately

[`.dockerignore`](.dockerignore) is an allowlist: add any new file or directory the build needs to it.

```sh
pnpm docker:build
pnpm docker:run          # http://localhost:8080
```

## AI assistants

The principles behind this template — the TypeScript setup, lint rules, layout, file naming, testing, formatting, the Docker image and dependency rules — are written up as an AI agent skill in [`.agents/skills/teneff-react-conventions/SKILL.md`](.agents/skills/teneff-react-conventions/SKILL.md). It is also the quickest summary of the conventions for human contributors.

To use the skill in an app built from this template, install it with the [`skills`](https://github.com/vercel-labs/skills) CLI. It links back to this repository as the reference implementation.

```sh
npx skills add Teneff/ts-react-template --skill teneff-react-conventions
npx skills update   # pull later changes
```
