/// <reference types="vite/client" />

interface ImportMetaEnv {
  /** Optional override for the repo shown in the Live API demo, e.g. "oni-ai/ai-connectivity-demo-ab12cd". */
  readonly VITE_DEMO_REPO?: string
}

interface ImportMeta {
  readonly env: ImportMetaEnv
}
