/** Hero — the thesis: AI stops being a chatbot when it can operate. */
export function Hero() {
  return (
    <section className="hero" id="top">
      <div className="shell hero-grid">
        <div className="hero-main">
          <p className="kicker reveal" style={{ animationDelay: '0.05s' }}>
            From Chatbot to Operator
          </p>

          <h1 className="hero-title">
            <span className="reveal" style={{ animationDelay: '0.12s' }}>
              The model is the
            </span>
            <span className="reveal hero-strike" style={{ animationDelay: '0.22s' }}>
              brain.
            </span>
            <span className="reveal hero-accent" style={{ animationDelay: '0.34s' }}>
              Connectivity
            </span>
            <span className="reveal" style={{ animationDelay: '0.46s' }}>
              is the nervous system.
            </span>
          </h1>

          <p className="hero-lede reveal" style={{ animationDelay: '0.58s' }}>
            An LLM on its own can only <em>answer</em>. The value appears the moment
            it can <strong>act</strong> — safely reaching real systems through{' '}
            <span className="tag">APIs</span>, <span className="tag">CLIs</span>,{' '}
            <span className="tag">MCP servers</span>, <span className="tag">GitHub</span>{' '}
            and <span className="tag">Azure</span>. This very page was generated and
            shipped to the cloud by an AI agent doing exactly that.
          </p>

          <div className="hero-cta reveal" style={{ animationDelay: '0.7s' }}>
            <a className="btn btn-primary" href="#architecture">
              Trace the signal
              <span aria-hidden="true">→</span>
            </a>
            <a className="btn btn-ghost" href="#live">
              Run a live API call
            </a>
          </div>
        </div>

        <aside className="hero-card reveal" style={{ animationDelay: '0.6s' }}>
          <div className="hero-card-head mono">
            <span>agent.session</span>
            <span className="hero-card-live">● live</span>
          </div>
          <pre className="hero-card-body mono">
            <code>
              <span className="c-dim">$</span> az account show <span className="c-dim">--query name</span>
              {'\n'}
              <span className="c-ok">"Azure subscription 1"</span>
              {'\n\n'}
              <span className="c-dim">$</span> gh repo create <span className="c-amber">ai-connectivity-demo</span> --public
              {'\n'}
              <span className="c-ok">✓ created · pushed main</span>
              {'\n\n'}
              <span className="c-dim">$</span> az staticwebapp create <span className="c-dim">--sku</span> <span className="c-teal">Free</span>
              {'\n'}
              <span className="c-ok">✓ deploy queued → GitHub Actions</span>
              {'\n\n'}
              <span className="c-dim">›</span> mcp:playwright <span className="c-dim">open</span> <span className="c-amber">live-url</span>
              {'\n'}
              <span className="c-ok">✓ 200 OK · screenshot captured</span>
            </code>
          </pre>
        </aside>
      </div>

      <div className="hero-rule shell">
        <span className="mono">SCROLL</span>
        <span className="hero-rule-line" aria-hidden="true" />
        <span className="mono">LLM → API → CLI → MCP → ACTIONS → AZURE</span>
      </div>
    </section>
  )
}
