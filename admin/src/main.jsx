import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.jsx'

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <App />
  </StrictMode>,
)

// Fade out the branded boot preloader once React has painted.
const hideBoot = () => {
  const boot = document.getElementById('boot')
  if (!boot) return
  boot.classList.add('done')
  setTimeout(() => boot.remove(), 300)
}
requestAnimationFrame(hideBoot)
setTimeout(hideBoot, 900) // fallback if rAF is throttled (background tab / headless)
