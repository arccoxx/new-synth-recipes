-- view_portal_synthesis.hs
-- A portal is a lens onto a continuum.
-- You don't copy the space. You open a window.

module ViewPortal where

-- A portal is a function from view-coordinates to world-coordinates
type Portal = (Double, Double) -> (Double, Double)

-- Identity portal: the view IS the world
identity :: Portal
identity = id

-- Zoom portal: scale the view
zoom :: Double -> Portal
zoom s (x, y) = (x / s, y / s)

-- Pan portal: shift the view
pan :: (Double, Double) -> Portal
pan (dx, dy) (x, y) = (x + dx, y + dy)

-- Compose portals: nested views
compose :: Portal -> Portal -> Portal
compose = (.)

-- The synthesis: the portal doesn't store anything.
-- It generates the view on demand, like a thunk.
-- Background loading = prefetching the portal's
-- resolution as the frame renders.
render :: Portal -> [(Double, Double)] -> [(Double, Double)]
render p = map p
