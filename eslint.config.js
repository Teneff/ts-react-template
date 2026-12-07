import react from '@teneff/eslint-config/react'
import { defineConfig, globalIgnores } from 'eslint/config'

export default defineConfig(
  globalIgnores(['dist/', 'coverage/', 'pnpm-lock.yaml']),
  react({ tsconfigRootDir: import.meta.dirname }),
)
