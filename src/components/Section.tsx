import type { ReactNode } from 'react'
import { useInView } from '../hooks/useInView'

interface SectionProps {
  id?: string
  className?: string
  children: ReactNode
}

/** A page section that fades/rises into view on scroll. */
export function Section({ id, className = '', children }: SectionProps) {
  const { ref, inView } = useInView<HTMLElement>()
  return (
    <section
      id={id}
      ref={ref}
      className={`section ${inView ? 'in' : ''} ${className}`}
    >
      {children}
    </section>
  )
}
