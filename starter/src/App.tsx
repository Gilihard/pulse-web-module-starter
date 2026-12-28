import { Navigate, Route, Routes } from 'react-router-dom'
import { AppShell } from '@/components/AppShell'
import { Production } from '@/pages/Production'

export default function App() {
  return (
    <Routes>
      <Route element={<AppShell />}>
        <Route path="/prod" element={<Production />} />
        <Route path="*" element={<Navigate to="/prod" replace />} />
      </Route>
    </Routes>
  )
}
