---
name: teneff-react-conventions
description: Principles and conventions of the Teneff TypeScript + React template (Teneff/ts-react-template) and the apps built from it. Use when adding or changing components, tests, TypeScript or tool configuration, dependencies, Docker or CI in such an app, or when reviewing a change to one.
---

# Teneff React conventions

These are the principles of the [Teneff/ts-react-template](https://github.com/Teneff/ts-react-template) React single-page app template. They apply to the template and to every app created from it. They are deliberate: follow them when writing code, and say so if a change needs to break one.

Paths below (`src/main.tsx`, `vitest.config.ts`...) are relative to the app's root. If the app you are working in has drifted from this layout, follow its existing structure and point out where it differs, rather than restructuring it unasked.

## Reference implementation

The template repository is the canonical example of every rule here. When unsure how a rule looks in code, read the matching file there instead of guessing:

- Entry point: [`src/main.tsx`](https://github.com/Teneff/ts-react-template/blob/main/src/main.tsx)
- Component and its test: [`src/App.tsx`](https://github.com/Teneff/ts-react-template/blob/main/src/App.tsx), [`src/App.test.tsx`](https://github.com/Teneff/ts-react-template/blob/main/src/App.test.tsx)
- Test setup: [`vitest.config.ts`](https://github.com/Teneff/ts-react-template/blob/main/vitest.config.ts), [`src/test/setup.ts`](https://github.com/Teneff/ts-react-template/blob/main/src/test/setup.ts)
- Lint rules: [`eslint.config.js`](https://github.com/Teneff/ts-react-template/blob/main/eslint.config.js)
- Formatting: [`.prettierrc`](https://github.com/Teneff/ts-react-template/blob/main/.prettierrc)
- Docker image: [`Dockerfile`](https://github.com/Teneff/ts-react-template/blob/main/Dockerfile), [`docker/nginx.conf`](https://github.com/Teneff/ts-react-template/blob/main/docker/nginx.conf), [`.dockerignore`](https://github.com/Teneff/ts-react-template/blob/main/.dockerignore)
- Quality gate: [`package.json`](https://github.com/Teneff/ts-react-template/blob/main/package.json) scripts and [`.github/workflows/ci.yml`](https://github.com/Teneff/ts-react-template/blob/main/.github/workflows/ci.yml)

Install this skill into another project with `npx skills add Teneff/ts-react-template --skill teneff-react-conventions`, and refresh it with `npx skills update`.

## Stack

React 19, Vite 8, TypeScript, zod, pnpm, Vitest + React Testing Library (jsdom), ESLint, Prettier, nginx for serving the build. Tooling runs on Node 24. Check `package.json` for current versions.

## Principles

### 1. Two TypeScript projects, one type gate

- `tsconfig.json` only references two projects: **`tsconfig.app.json`** covers `src/` (browser code, DOM types, `vite/client`), **`tsconfig.node.json`** covers the tooling config files (`vite.config.ts`, `vitest.config.ts`, Node types). A new root-level `*.config.ts` must be added to `tsconfig.node.json`'s `include`.
- `pnpm typecheck` (`tsc -b`) is the type gate; it never emits. `pnpm build` runs it before `vite build`, because Vite itself only strips types.
- **Only erasable syntax**: no `enum`, `namespace` or constructor parameter properties (`erasableSyntaxOnly`).
- **Import local files with their extension** (`import App from './App.tsx'`) and use `import type` for type-only imports (`verbatimModuleSyntax`).
- Two TypeScript versions are installed on purpose, as the TypeScript team recommends: `@typescript/native` is TypeScript 7 and provides the `tsc` that `typecheck` and `build` run; `typescript` is the TypeScript 6 compatibility package (`@typescript/typescript6`), needed only by typescript-eslint. `pnpm-workspace.yaml` allows typescript-eslint's optional TypeScript 7.1+ peer to be 7.0. Don't rename them or drop TypeScript 6 until typescript-eslint supports TypeScript 7.

### 2. Strict lint rules are fixed in code, not disabled

- ESLint uses the `react` config from the shared [`@teneff/eslint-config`](https://github.com/Teneff/eslint-config) package: typescript-eslint's `strictTypeChecked` and `stylisticTypeChecked` rules on all TypeScript, `react-hooks` and `react-refresh` on `src/`, Vitest rules on tests, and JSON, Markdown and YAML linting. Change shared rules in that package; add project-specific overrides as config objects after `react(...)` in `eslint.config.js`.
- **No non-null assertions** (`!`). Check and throw a descriptive error instead:

  ```tsx
  const root = document.getElementById('root')
  if (!root) throw new Error('Root element #root not found')
  ```

- **Arrow functions that call something returning `void` use braces**, as in event handlers: `onClick={() => { setCount((c) => c + 1) }}`.
- Don't add `eslint-disable` comments to get past a rule. If a rule is genuinely wrong for a case, say so and explain why.

### 3. Layout

```text
src/
  main.tsx          entry point: mounts <App /> into #root
  App.tsx           root component
  *.test.tsx        tests, colocated with the module they test
  test/setup.ts     Vitest setup: jest-dom matchers, cleanup after each test
  assets/           images and SVGs imported from components
public/             files served as-is at the site root
docker/nginx.conf   nginx config for the Docker image
```

- Tests are colocated as `<Module>.test.tsx` (or `.test.ts`), one test file per module.
- `src/main.tsx` is excluded from coverage; keep it to mounting only, with no logic worth testing.

### 4. File naming

- A file exporting a React component or a class is named exactly like it, in PascalCase: `App.tsx`.
- Every other file is camelCase: `setup.ts`, `formatDate.ts`. Never kebab-case.
- Case-only renames: on case-insensitive file systems (the macOS default), use a two-step `git mv` via a temporary name.

### 5. Testing

- Vitest with React Testing Library in jsdom. `vitest.config.ts` merges `vite.config.ts`, so tests use the same plugins as the app.
- **Import `describe`, `it`, `expect` and friends from `vitest` explicitly**; globals are off.
- Query the way a user would: prefer `getByRole` with an accessible name, then `getByLabelText` and `getByText`. Avoid test IDs and querying by CSS class.
- Drive interactions with `userEvent.setup()` and `await` each action. Don't use `fireEvent` when `userEvent` can do it.
- Assert with jest-dom matchers (`toHaveTextContent`, `toBeVisible`...), registered in `src/test/setup.ts`.

### 6. Formatting and imports

- Prettier with single quotes, no semicolons, trailing commas, 100-character lines and LF line endings. `.prettierrc` is a copy of `@teneff/eslint-config`'s `prettierrc.json`; keep them in sync. Prettier runs inside ESLint through `eslint-plugin-prettier`, so formatting differences are lint errors and `pnpm lint:fix` fixes them. There are no separate format scripts. ESLint covers TS, JS, JSON, Markdown and YAML; CSS and HTML are formatted only by the Prettier editor extension on save.
- Imports are sorted by `@ianvs/prettier-plugin-sort-imports`: built-ins, then packages, a blank line, then relative imports. Side-effect imports such as `import './App.css'` are never moved, because CSS order matters; place them yourself.
- `prettier-plugin-packagejson` keeps `package.json` keys in a standard order. Don't fight it.
- VS Code settings in `.vscode/` are shared in the repo on purpose (ESLint fixes on save, including formatting; Prettier formats the files ESLint doesn't lint; recommended extensions). Don't git-ignore them.

### 7. Serving: a static build behind nginx

- The `Dockerfile` builds the app with Node and pnpm, then copies `dist/` into `nginxinc/nginx-unprivileged`, which runs as a non-root user on port 8080 with a `HEALTHCHECK`.
- `docker/nginx.conf` serves `index.html` for unknown paths (client-side routing), caches fingerprinted files under `/assets/` for a year, and marks everything else `no-cache` so new deployments are picked up.
- **`.dockerignore` is an allowlist.** A new file or directory the build needs (a config file, a new top-level folder) must be added to it, or the image build fails.

### 8. Tooling and dependencies

- **pnpm**, pinned by `packageManager` and run through Corepack. No other package manager.
- pnpm 11 enforces a minimum release age: packages published within the last day are rejected. Only our own `@teneff/*` packages are exempt (`minimumReleaseAgeExclude` in `pnpm-workspace.yaml`). Don't relax the policy further to install a brand-new version; wait, or pin the previous one.
- `@types/node` follows the Node major in `.nvmrc` (24), not the latest. `pnpm outdated` will always list it.
- Before upgrading a Vite companion package (`@vitejs/*`), check that the installed Vite version supports it as a peer (`pnpm peers check`). Don't upgrade past what Vite supports.
- Scripts: `pnpm start` runs the dev server (there is no `dev` script), `pnpm build`, `pnpm preview`, `pnpm test`, `pnpm test:watch`, `pnpm test:coverage`, `pnpm lint`, `pnpm lint:fix`.
- `pnpm check` = typecheck + lint (which includes formatting) + tests. CI runs the same steps plus coverage and `pnpm build`, and builds the Docker image. It must pass before you finish.
- Markdown, JSON and YAML are linted too: give every fenced code block a language.

## Checklists

**Add a component:** create `src/<Name>.tsx` (or a subdirectory once `src/` grows) exporting the component, colocate `<Name>.test.tsx` that renders it and covers its interactions through roles and `userEvent`, and import it with the `.tsx` extension.

**Add a dependency:** `pnpm add` (or `pnpm add -D` for tooling), check `pnpm peers check` is clean, and run `pnpm check`. If the build needs a new file or folder, add it to `.dockerignore`.

**Add a tool config file:** add it to `tsconfig.node.json`'s `include` if it is TypeScript, to `.dockerignore` if the build reads it, and lint it with `pnpm lint`.

## Workflow

- Commit each logical change on its own with a meaningful message (subject plus a body explaining _why_ when it isn't obvious). Split unrelated changes.
- Run `pnpm check` before committing. If you touched the `Dockerfile`, `docker/nginx.conf`, `.dockerignore` or anything the build copies, also build and run the image: `/` and an unknown path should both return 200, and `/assets/` files should carry the long cache header.
- Update the README whenever you change behavior, scripts or layout.
