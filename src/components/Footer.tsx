export function Footer() {
  const stack = ['AI Coding Agent', 'MCP', 'GitHub CLI', 'Azure CLI', 'GitHub Actions']
  return (
    <footer className="footer">
      <div className="shell footer-grid">
        <div className="footer-mark">
          <span className="footer-logo" aria-hidden="true">
            <span className="dot" />
          </span>
          <span className="footer-title mono">AI&nbsp;CONNECTIVITY&nbsp;/&nbsp;operator&nbsp;console</span>
        </div>

        <p className="footer-line">
          Demo built using{' '}
          {stack.map((s, i) => (
            <span key={s}>
              <span className="footer-tag">{s}</span>
              {i < stack.length - 1 && <span className="footer-plus" aria-hidden="true"> + </span>}
            </span>
          ))}
          .
        </p>

        <p className="footer-thesis">
          “The future of AI products will be judged by how safely and effectively
          they connect to real systems.”
        </p>

        <div className="footer-meta mono">
          <span>LLM → API → CLI → MCP → ACTIONS → AZURE</span>
          <span>Azure Static Web Apps · Free tier · $0</span>
        </div>
      </div>
    </footer>
  )
}
