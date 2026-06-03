import { Section } from './Section'

interface Principle {
  title: string
  desc: string
}

const PRINCIPLES: Principle[] = [
  { title: 'Least privilege', desc: 'Scoped tokens and fine-grained permissions. The agent gets the minimum it needs — nothing more.' },
  { title: 'Allowlists', desc: 'Only approved tools and commands are reachable. No open-ended access to the shell or the network.' },
  { title: 'Human approval', desc: 'Destructive or outward-facing actions pause for a person. Create, delete, deploy — all gated.' },
  { title: 'Audit logs', desc: 'Every tool call is recorded: what ran, with which inputs, and what it returned.' },
  { title: 'No raw shell', desc: 'The agent drives named, reviewable tools — not an arbitrary terminal it can do anything with.' },
  { title: 'No secrets in prompts', desc: 'Tokens live in vaults and encrypted CI secrets, never pasted into the model context or committed.' },
  { title: 'Dev / stage / prod split', desc: 'Experiments run in disposable environments. Production is a separate, protected boundary.' },
  { title: 'Disposable by design', desc: 'Everything in this demo is uniquely named and removed with a single cleanup command.' },
]

export function SecuritySection() {
  return (
    <Section id="security" className="security">
      <div className="shell">
        <header className="sec-head">
          <p className="kicker">05 — Connected, not careless</p>
          <h2 className="sec-title">
            Power without guardrails is a liability. Here is the safety model.
          </h2>
          <p className="sec-lede">
            Giving AI the ability to act only pays off when each action is bounded,
            reviewable, and reversible. These are the principles this demo follows.
          </p>
        </header>

        <div className="sec-grid">
          {PRINCIPLES.map((p, i) => (
            <article className="guard" key={p.title}>
              <span className="guard-n mono">{String(i + 1).padStart(2, '0')}</span>
              <span className="guard-shield" aria-hidden="true">
                <svg viewBox="0 0 24 24" width="20" height="20" fill="none">
                  <path
                    d="M12 2.5l7 2.6v5.4c0 4.4-3 8.3-7 9.5-4-1.2-7-5.1-7-9.5V5.1l7-2.6z"
                    stroke="currentColor"
                    strokeWidth="1.6"
                    strokeLinejoin="round"
                  />
                  <path d="M8.6 12.2l2.3 2.3 4.5-4.7" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" />
                </svg>
              </span>
              <h3 className="guard-title">{p.title}</h3>
              <p className="guard-desc">{p.desc}</p>
            </article>
          ))}
        </div>
      </div>
    </Section>
  )
}
