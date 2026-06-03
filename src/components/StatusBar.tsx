/** Fixed top telemetry strip — sets the "live operations console" tone. */
export function StatusBar() {
  return (
    <header className="statusbar">
      <div className="statusbar-inner shell">
        <span className="statusbar-brand">
          <span className="dot" aria-hidden="true" />
          AI&nbsp;CONNECTIVITY<span className="statusbar-sep">/</span>
          <span className="statusbar-sub">operator&nbsp;console</span>
        </span>
        <nav className="statusbar-nav" aria-label="Sections">
          <a href="#architecture">architecture</a>
          <a href="#pillars">api · cli · mcp</a>
          <a href="#live">live&nbsp;api</a>
          <a href="#security">security</a>
        </nav>
        <span className="statusbar-status mono">
          <span className="pulse" aria-hidden="true" />
          SYSTEMS&nbsp;ONLINE
        </span>
      </div>
    </header>
  )
}
