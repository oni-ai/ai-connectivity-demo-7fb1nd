import type { CSSProperties } from 'react'
import { Section } from './Section'

type NodeKind = 'brain' | 'api' | 'cli' | 'mcp' | 'cicd' | 'cloud'

interface FlowNode {
  id: string
  label: string
  sub: string
  kind: NodeKind
  glyph: string // short mono glyph
}

const NODES: FlowNode[] = [
  { id: 'llm', label: 'LLM', sub: 'reasoning', kind: 'brain', glyph: '◇' },
  { id: 'api', label: 'API', sub: 'service access', kind: 'api', glyph: '{ }' },
  { id: 'cli', label: 'CLI', sub: 'command exec', kind: 'cli', glyph: '$_' },
  { id: 'mcp', label: 'MCP', sub: 'tool standard', kind: 'mcp', glyph: '⌘' },
  { id: 'gha', label: 'GitHub Actions', sub: 'build · deploy', kind: 'cicd', glyph: '⟳' },
  { id: 'azure', label: 'Azure', sub: 'live runtime', kind: 'cloud', glyph: '☁' },
]

export function ArchitectureDiagram() {
  return (
    <Section id="architecture" className="arch">
      <div className="shell">
        <header className="sec-head">
          <p className="kicker">01 — The connectivity umbrella</p>
          <h2 className="sec-title">
            One signal, six systems. The agent carries intent from thought to
            running software.
          </h2>
          <p className="sec-lede">
            Watch the pulse travel. Each hop is a different <em>kind</em> of
            connection — and the demo exercises every one of them, live.
          </p>
        </header>

        <div className="arch-flow" role="list" aria-label="Connectivity pipeline">
          {NODES.map((n, i) => (
            <div className="arch-cell" key={n.id} role="listitem">
              <div className={`arch-node k-${n.kind}`}>
                <span className="arch-glyph mono" aria-hidden="true">
                  {n.glyph}
                </span>
                <span className="arch-label">{n.label}</span>
                <span className="arch-sub mono">{n.sub}</span>
              </div>
              {i < NODES.length - 1 && (
                <div
                  className="arch-link"
                  aria-hidden="true"
                  style={{ '--i': i } as CSSProperties}
                >
                  <span className="arch-link-line" />
                  <span className="arch-pulse" />
                </div>
              )}
            </div>
          ))}
        </div>

        <div className="arch-legend mono">
          <span><b className="k-api">API</b> — talk to one service over HTTP</span>
          <span><b className="k-cli">CLI</b> — run real commands on tools &amp; cloud</span>
          <span><b className="k-mcp">MCP</b> — one standard socket for many tools</span>
        </div>
      </div>
    </Section>
  )
}
