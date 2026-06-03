import { Section } from './Section'

interface Pillar {
  n: string
  kind: 'api' | 'cli' | 'mcp'
  title: string
  tagline: string
  body: string
  example: string
  bullets: string[]
}

const PILLARS: Pillar[] = [
  {
    n: '01',
    kind: 'api',
    title: 'API',
    tagline: 'Connects AI to one external service',
    body: 'A direct, service-specific contract. The agent sends an HTTP request and gets structured data back — fast, precise, but you wire up each service by hand.',
    example: 'GET api.github.com/repos/{owner}/{repo}\n→ { stars, forks, language, … }',
    bullets: ['Service-specific', 'Request / response', 'You handle auth & shape'],
  },
  {
    n: '02',
    kind: 'cli',
    title: 'CLI',
    tagline: 'Lets AI operate developer & cloud tools',
    body: 'Command-level execution. The same trusted tools your engineers use — az, gh, git — driven by the agent. Powerful, scriptable, and auditable, with humans able to gate every step.',
    example: '$ az staticwebapp create --sku Free\n$ gh secret set AZURE_…_TOKEN',
    bullets: ['Command execution', 'Reuses real tooling', 'Allowlist + approvals'],
  },
  {
    n: '03',
    kind: 'mcp',
    title: 'MCP',
    tagline: 'Standardizes tool & context access for AI',
    body: 'The Model Context Protocol is one open socket between the agent and many tools. Add a server, the agent instantly gains its tools and context — no bespoke glue per integration.',
    example: 'mcp:playwright → open(live-url)\n→ snapshot + screenshot + 200 OK',
    bullets: ['Standard interface', 'Tools + context + prompts', 'Swap servers, not code'],
  },
]

export function PillarCards() {
  return (
    <Section id="pillars" className="pillars">
      <div className="shell">
        <header className="sec-head">
          <p className="kicker">02 — Three ways AI reaches the world</p>
          <h2 className="sec-title">API, CLI, and MCP are not rivals. They are layers.</h2>
        </header>

        <div className="pillar-grid">
          {PILLARS.map((p) => (
            <article className={`pillar k-${p.kind}`} key={p.n}>
              <div className="pillar-top">
                <span className="pillar-n mono">{p.n}</span>
                <h3 className="pillar-title">{p.title}</h3>
              </div>
              <p className="pillar-tagline">{p.tagline}</p>
              <p className="pillar-body">{p.body}</p>
              <pre className="pillar-example mono">
                <code>{p.example}</code>
              </pre>
              <ul className="pillar-bullets">
                {p.bullets.map((b) => (
                  <li key={b}>
                    <span className="tick" aria-hidden="true">→</span>
                    {b}
                  </li>
                ))}
              </ul>
            </article>
          ))}
        </div>

        <p className="pillar-foot mono">
          API = <span className="k-api">specific</span>&nbsp;&nbsp;·&nbsp;&nbsp;CLI ={' '}
          <span className="k-cli">executable</span>&nbsp;&nbsp;·&nbsp;&nbsp;MCP ={' '}
          <span className="k-mcp">standard</span>. MCP often <em>wraps</em> APIs and
          CLIs so the agent sees one consistent surface.
        </p>
      </div>
    </Section>
  )
}
