import { useEffect, useRef, useState } from 'react'

/**
 * Reveal-on-scroll. Returns a ref + whether it has entered the viewport.
 * Degrades gracefully: if IntersectionObserver is unavailable, content is
 * shown immediately so nothing is ever hidden behind JS.
 */
export function useInView<T extends HTMLElement = HTMLDivElement>(
  rootMargin = '-12% 0px',
) {
  const ref = useRef<T | null>(null)
  const [inView, setInView] = useState(false)

  useEffect(() => {
    const el = ref.current
    if (!el || typeof IntersectionObserver === 'undefined') {
      setInView(true)
      return
    }
    const obs = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            setInView(true)
            obs.disconnect()
          }
        }
      },
      { rootMargin, threshold: 0.08 },
    )
    obs.observe(el)
    // Safety net: never leave a section hidden if it is never scrolled into
    // view (e.g. full-page screenshots, deep links, very tall viewports).
    const fallback = window.setTimeout(() => setInView(true), 1400)
    return () => {
      obs.disconnect()
      window.clearTimeout(fallback)
    }
  }, [rootMargin])

  return { ref, inView }
}
