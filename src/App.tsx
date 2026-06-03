import './App.css'
import { StatusBar } from './components/StatusBar'
import { Hero } from './components/Hero'
import { ArchitectureDiagram } from './components/ArchitectureDiagram'
import { PillarCards } from './components/PillarCards'
import { LiveApiDemo } from './components/LiveApiDemo'
import { BuildStory } from './components/BuildStory'
import { SecuritySection } from './components/SecuritySection'
import { Footer } from './components/Footer'

export default function App() {
  return (
    <>
      <StatusBar />
      <main>
        <Hero />
        <ArchitectureDiagram />
        <PillarCards />
        <LiveApiDemo />
        <BuildStory />
        <SecuritySection />
      </main>
      <Footer />
    </>
  )
}
