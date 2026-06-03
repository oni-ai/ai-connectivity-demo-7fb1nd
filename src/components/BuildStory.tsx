import { Section } from './Section'

interface Step {
  n: string
  tool: string
  kind: 'cli' | 'mcp' | 'cicd' | 'cloud' | 'api'
  text: string
}

const STEPS: Step[] = [
  { n: '1', tool: 'CLI · az', kind: 'cli', text: 'Inspected the environment and created an Azure resource group.' },
  { n: '2', tool: 'CLI · gh', kind: 'cli', text: 'Created a public GitHub repository and pushed the generated app.' },
  { n: '3', tool: 'CLI · az', kind: 'cloud', text: 'Provisioned an Azure Static Web App on the Free tier and read its deploy token.' },
  { n: '4', tool: 'CLI · gh', kind: 'cli', text: 'Stored the token as an encrypted GitHub secret — never written to disk.' },
  { n: '5', tool: 'GitHub Actions', kind: 'cicd', text: 'A push to main triggered the workflow: build the Vite app, deploy to Azure.' },
  { n: '6', tool: 'MCP · Playwright', kind: 'mcp', text: 'The agent opened the live URL through MCP and screenshotted it to confirm 200 OK.' },
]

export function BuildStory() {
  return (
    <Section id="built" className="built">
      <div className="shell">
        <header className="sec-head">
          <p className="kicker">04 — Receipts</p>
          <h2 className="sec-title">
            This repository wrote and deployed itself — with a human approving every
            consequential step.
          </h2>
          <p className="sec-lede">
            Nothing here is a mock-up. An AI coding agent performed each action below
            using real CLIs, GitHub Actions, and an MCP server.
          </p>
        </header>

        <ol className="timeline">
          {STEPS.map((s) => (
            <li className={`tl-item k-${s.kind}`} key={s.n}>
              <span className="tl-node mono">{s.n}</span>
              <div className="tl-body">
                <span className="tl-tool mono">{s.tool}</span>
                <p className="tl-text">{s.text}</p>
              </div>
            </li>
          ))}
        </ol>
      </div>
    </Section>
  )
}
