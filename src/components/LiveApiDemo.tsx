import { useEffect, useState, useCallback } from 'react'
import { Section } from './Section'

interface RepoData {
  full_name: string
  description: string | null
  stargazers_count: number
  forks_count: number
  open_issues_count: number
  language: string | null
  html_url: string
  pushed_at: string
  owner: { login: string; avatar_url: string }
}

const FALLBACK_REPO = import.meta.env.VITE_DEMO_REPO ?? 'microsoft/vscode'

function fmt(n: number): string {
  if (n >= 1000) return (n / 1000).toFixed(n >= 10000 ? 0 : 1) + 'k'
  return String(n)
}

function timeAgo(iso: string): string {
  const then = new Date(iso).getTime()
  if (Number.isNaN(then)) return '—'
  const days = Math.floor((Date.now() - then) / 86_400_000)
  if (days <= 0) return 'today'
  if (days === 1) return 'yesterday'
  if (days < 30) return `${days} days ago`
  if (days < 365) return `${Math.floor(days / 30)} mo ago`
  return `${Math.floor(days / 365)} yr ago`
}

export function LiveApiDemo() {
  const [repo, setRepo] = useState(FALLBACK_REPO)
  const [data, setData] = useState<RepoData | null>(null)
  const [status, setStatus] = useState<'idle' | 'loading' | 'ok' | 'error'>('idle')
  const [error, setError] = useState('')

  // On mount, prefer the repo this very site was deployed from (written by the
  // deploy script into /demo-config.json). Falls back to a stable public repo.
  useEffect(() => {
    let cancelled = false
    fetch('/demo-config.json')
      .then((r) => (r.ok ? r.json() : null))
      .then((cfg) => {
        if (!cancelled && cfg?.repo && typeof cfg.repo === 'string') {
          setRepo(cfg.repo.trim())
        }
      })
      .catch(() => {
        /* keep fallback */
      })
    return () => {
      cancelled = true
    }
  }, [])

  const run = useCallback(async () => {
    const slug = repo.trim().replace(/^https?:\/\/github\.com\//, '').replace(/\/$/, '')
    if (!/^[\w.-]+\/[\w.-]+$/.test(slug)) {
      setStatus('error')
      setError('Enter a repository as owner/name, e.g. microsoft/vscode')
      return
    }
    setStatus('loading')
    setError('')
    try {
      const res = await fetch(`https://api.github.com/repos/${slug}`, {
        headers: { Accept: 'application/vnd.github+json' },
      })
      if (res.status === 403 || res.status === 429) {
        const remaining = res.headers.get('x-ratelimit-remaining')
        throw new Error(
          remaining === '0'
            ? 'GitHub API rate limit reached for this network (60/hr unauthenticated). Try again shortly — the result above is still valid.'
            : 'GitHub API rejected the request (rate limited).',
        )
      }
      if (res.status === 404) throw new Error(`Repository "${slug}" not found or is private.`)
      if (!res.ok) throw new Error(`GitHub API returned HTTP ${res.status}.`)
      const json = (await res.json()) as RepoData
      setData(json)
      setStatus('ok')
    } catch (e) {
      setStatus('error')
      setError(e instanceof Error ? e.message : 'Request failed.')
    }
  }, [repo])

  return (
    <Section id="live" className="live">
      <div className="shell">
        <header className="sec-head">
          <p className="kicker">03 — Proof of life</p>
          <h2 className="sec-title">A real API call, right now, from your browser.</h2>
          <p className="sec-lede">
            No backend. The button below hits the public GitHub REST API and renders
            live data — the simplest possible demonstration of an AI-built app
            reaching an external service.
          </p>
        </header>

        <div className="console">
          <div className="console-bar mono">
            <span className="console-dots" aria-hidden="true">
              <i /><i /><i />
            </span>
            <span className="console-title">GET&nbsp;·&nbsp;api.github.com/repos/{repo}</span>
            <span className={`console-stat s-${status}`}>
              {status === 'idle' && 'ready'}
              {status === 'loading' && 'fetching…'}
              {status === 'ok' && '200 OK'}
              {status === 'error' && 'error'}
            </span>
          </div>

          <div className="console-body">
            <div className="console-input">
              <label htmlFor="repo" className="mono">repo&nbsp;»</label>
              <input
                id="repo"
                className="mono"
                value={repo}
                spellCheck={false}
                autoCapitalize="off"
                autoCorrect="off"
                onChange={(e) => setRepo(e.target.value)}
                onKeyDown={(e) => e.key === 'Enter' && run()}
                placeholder="owner/name"
                aria-label="GitHub repository (owner/name)"
              />
              <button className="btn btn-primary" onClick={run} disabled={status === 'loading'}>
                {status === 'loading' ? 'Calling…' : 'Fetch repo'}
                {status !== 'loading' && <span aria-hidden="true">↵</span>}
              </button>
            </div>

            {status === 'error' && (
              <p className="console-error mono" role="alert">! {error}</p>
            )}

            {data ? (
              <div className={`repo-card ${status === 'loading' ? 'is-stale' : ''}`}>
                <div className="repo-head">
                  <img
                    className="repo-avatar"
                    src={data.owner.avatar_url}
                    alt=""
                    width={44}
                    height={44}
                    loading="lazy"
                  />
                  <div>
                    <a className="repo-name" href={data.html_url} target="_blank" rel="noreferrer">
                      {data.full_name}
                    </a>
                    <p className="repo-desc">{data.description ?? 'No description provided.'}</p>
                  </div>
                </div>
                <dl className="repo-stats">
                  <div><dt className="mono">stars</dt><dd>★ {fmt(data.stargazers_count)}</dd></div>
                  <div><dt className="mono">forks</dt><dd>⑂ {fmt(data.forks_count)}</dd></div>
                  <div><dt className="mono">issues</dt><dd>{fmt(data.open_issues_count)}</dd></div>
                  <div><dt className="mono">language</dt><dd>{data.language ?? '—'}</dd></div>
                  <div><dt className="mono">last push</dt><dd>{timeAgo(data.pushed_at)}</dd></div>
                </dl>
              </div>
            ) : (
              <div className="repo-empty mono">
                {status === 'loading'
                  ? '> opening socket to api.github.com …'
                  : '> press “Fetch repo” to make the call'}
              </div>
            )}
          </div>
        </div>
        <p className="live-foot mono">
          This is the <span className="k-api">API</span> layer. The same agent that
          built this page also drove the <span className="k-cli">CLI</span> and{' '}
          <span className="k-mcp">MCP</span> layers to ship it.
        </p>
      </div>
    </Section>
  )
}
