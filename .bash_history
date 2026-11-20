ll
yum install git 
git status
git --version
git status
git init
git remote add origin https://github.com/Ashok-6889/milk-shop.git
git branch -M main
git push -u origin main
git remote add origin https://github.com/Ashok-6889/milk-shop.git
https://github.com/Ashok-6889/milk-shop.git
git clone https://github.com/Ashok-6889/milk-shop.git
ll
git branch -M main
git push -u origin main
git pull origin main --allow-unrelated-histories
git push -u origin main
git credential reject <<EOF
protocol=https
host=github.com
username=Ashok-6889
EOF

git remote -v
git push -u origin main
git credential reject <<EOF
protocol=https
host=github.com
username=Ashok-6889
EOF

git push -u origin main
cd /root/milk-shop/frontend
nano src/app/page.tsx
vi  src/app/page.tsx
cd /root/milk-shop/frontend
npm run dev -- --hostname 0.0.0.0
kill 40993kill 40993
kill 40993
cd /root/milk-shop/frontend
cat next.config.ts
cd /root/milk-shop/frontend
cat > next.config.ts <<'EOF'
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  allowedDevOrigins: ["54.224.165.98"],
  cacheComponents: true,
  partialPrefetching: true,
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
EOF

npm run dev -- --hostname 0.0.0.0
cd /root/milk-shop/frontend
npm install @supabase/supabase-js
cd /root/milk-shop/frontend
mkdir -p scripts
cat > scripts/reset-admin-password.mjs <<'EOF'
import { createClient } from '@supabase/supabase-js';
import readline from 'node:readline/promises';

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
});

const secretKey = await rl.question('Enter Supabase Secret key: ');
const email = await rl.question('Enter admin email: ');
const password = await rl.question('Enter new password: ');

const supabase = createClient(
  'https://ezhgvmrxrcefkcgzrsep.supabase.co',
  secretKey,
  { auth: { autoRefreshToken: false, persistSession: false } }
);

try {
  const { data: users, error: listError } =
    await supabase.auth.admin.listUsers();

  if (listError) throw listError;

  const user = users.users.find(
    u => u.email?.toLowerCase() === email.toLowerCase()
  );

  if (!user) throw new Error('Admin user not found');

  const { error } = await supabase.auth.admin.updateUserById(
    user.id,
    { password }
  );

  if (error) throw error;

  console.log('Password updated successfully.');
} catch (error) {
  console.error('Reset failed:', error.message);
} finally {
  rl.close();
}
EOF

node scripts/reset-admin-password.mjs
cd /root/milk-shop/frontend
nano src/app/page.tsx
vi src/app/page.tsx
cd /root/milk-shop/frontend
grep -n -A18 -B5 "Admin access only\|Profile error\|Role mismatch" src/app/page.tsx
cd /root/milk-shop/frontend
sed -n '1,190p' src/app/page.tsx
cd /root/milk-shop/frontend
vi src/app/page.tsx
cd src/app/
ll
rm -rf page.tsx 
ll
vim page.tsx
npm run build
ll
rm -rf page.tsx 
vim page.tsx
cd /root/milk-shop/frontend
npm run build
cd /root/milk-shop/frontend
vi src/app/page.tsx
grep -n "localDate" src/app/page.tsx
grep -n -B 5 -A 8 "localDate" src/app/page.tsx
cat src/app/page.tsx
cat src/app/dashboard/page.tsx
cd /root/milk-shop/frontend
cp src/app/page.tsx /tmp/milk-dashboard-backup.tsx
cp src/app/page.tsx src/app/dashboard/page.tsx
cd /root/milk-shop/frontend
cp src/app/page.tsx /tmp/milk-dashboard-backup.tsx
cp src/app/page.tsx src/app/dashboard/page.tsx
p = Path("src/app/dashboard/page.tsx")
s = p.read_text()
s = s.replace(
    "const [date, setDate] = useState(localDate())",
    "const [date, setDate] = useState('')"
)
s = s.replace(
    "  const loadDashboard = useCallback(async () => {\n    setLoading(true)",
)
s = s.replace(
    "  useEffect(() => {\n    loadDashboard()\n  }, [loadDashboard])",
    """  useEffect(() => {
    const d = new Date()
    const year = d.getFullYear()
    const month = String(d.getMonth() + 1).padStart(2, '0')
    const day = String(d.getDate()).padStart(2, '0')
    setDate(`${year}-${month}-${day}`)
  }, [])

  useEffect(() => {
    if (date) loadDashboard()
  }, [date, loadDashboard])"""
)
p.write_text(s)
print("Dashboard date fix applied.")
cd /root/milk-shop/frontend
cp -f src/app/page.tsx /tmp/milk-dashboard-backup.tsx
cp -f src/app/page.tsx src/app/dashboard/page.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/dashboard/page.tsx")
s = p.read_text()

s = s.replace(
    "const [date, setDate] = useState(localDate())",
    "const [date, setDate] = useState('')"
)

s = s.replace(
    "  const loadDashboard = useCallback(async () => {\n    setLoading(true)",
    "  const loadDashboard = useCallback(async () => {\n    if (!date) return\n    setLoading(true)"
)

s = s.replace(
    "  useEffect(() => {\n    loadDashboard()\n  }, [loadDashboard])",
    """  useEffect(() => {
    const d = new Date()
    const year = d.getFullYear()
    const month = String(d.getMonth() + 1).padStart(2, '0')
    const day = String(d.getDate()).padStart(2, '0')
    setDate(`${year}-${month}-${day}`)
  }, [])

  useEffect(() => {
    if (date) loadDashboard()
  }, [date, loadDashboard])"""
)

p.write_text(s)
print("Dashboard date fix applied successfully.")
PY

vi src/app/page.tsx
cat  src/app/page.tsx
cd /root/milk-shop/frontend
cat > src/app/page.tsx <<'EOF'
'use client'

import { useState, type FormEvent } from 'react'
import { useRouter } from 'next/navigation'
import { supabase } from '@/lib/supabase'

export default function LoginPage() {
  const router = useRouter()

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')

  async function handleLogin(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    setLoading(true)
    setError('')

    try {
      const { data, error: loginError } =
        await supabase.auth.signInWithPassword({
          email,
          password,
        })

      if (loginError) throw loginError
      if (!data.user) throw new Error('Login failed')

      const { data: profile, error: profileError } =
        await supabase
          .from('profiles')
          .select('role')
          .eq('id', data.user.id)
          .single()

      if (profileError) throw profileError

      if (profile?.role !== 'admin') {
        await supabase.auth.signOut()
        throw new Error('Admin access only')
      }

      router.push('/dashboard')
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Unable to login'
      )
    } finally {
      setLoading(false)
    }
  }

  return (
    <main className="flex min-h-screen items-center justify-center bg-slate-100 p-4">
      <div className="w-full max-w-md rounded-2xl bg-white p-8 shadow-lg">
        <div className="mb-7 text-center">
          <h1 className="text-3xl font-bold text-green-800">
            Smart Milk Shop
          </h1>
          <p className="mt-2 text-sm text-slate-500">
            Admin Login
          </p>
        </div>

        <form onSubmit={handleLogin} className="space-y-5">
          <div>
            <label className="mb-2 block text-sm font-medium">
              Email
            </label>
            <input
              type="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="Enter admin email"
              className="w-full rounded-lg border border-slate-300 px-4 py-3"
            />
          </div>

          <div>
            <label className="mb-2 block text-sm font-medium">
              Password
            </label>
            <input
              type="password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="Enter password"
              className="w-full rounded-lg border border-slate-300 px-4 py-3"
            />
          </div>

          {error && (
            <div className="rounded-lg bg-red-50 p-3 text-sm text-red-700">
              {error}
            </div>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full rounded-lg bg-green-800 py-3 font-semibold text-white hover:bg-green-900 disabled:opacity-50"
          >
            {loading ? 'Logging in...' : 'Login'}
          </button>
        </form>
      </div>
    </main>
  )
}
EOF

head -10 src/app/page.tsx
cd /root/milk-shop/frontend
tail -15 src/app/page.tsx
grep -nE "useState|date.*return|setDate|new Date" src/app/dashboard/page.tsx
npm run build
cd /root/milk-shop/frontend
npm run start -- --hostname 0.0.0.0
cd /root/milk-shop/frontend
sed -n '1,180p' src/app/dashboard/page.tsx
sed -n '181,380p' src/app/dashboard/page.tsx
cd /root/milk-shop/frontend
cp src/app/dashboard/page.tsx /tmp/dashboard-backup.tsx
cd /root/milk-shop/frontend
python3 <<'PY'
from pathlib import Path

p = Path("src/app/dashboard/page.tsx")
s = p.read_text()

old = """  const [date, setDate] = useState('')
"""
new = """  const [date, setDate] = useState('')
  const [openingQty, setOpeningQty] = useState<Record<number, string>>({})
  const [savingOpening, setSavingOpening] = useState(false)
  const [openingMessage, setOpeningMessage] = useState('')
"""
assert old in s, "Date state location not found"
s = s.replace(old, new, 1)

old = """      setMilks(milkData)

      const rows = milkData.map((milk) => {
"""
new = """      setMilks(milkData)

      const openingInputs: Record<number, string> = {}
      for (const milk of milkData) {
        const existing = openingData.find(
          (x) => x.milk_type_id === milk.id
        )
        openingInputs[milk.id] =
          existing ? String(existing.qty) : ''
      }
      setOpeningQty(openingInputs)

      const rows = milkData.map((milk) => {
"""
assert old in s, "Milk data location not found"
s = s.replace(old, new, 1)

old = """  useEffect(() => {
    const d = new Date()
"""
new = """  async function saveOpeningStock() {
    if (!date) return

    const entries = milks
      .filter((milk) => openingQty[milk.id] !== undefined &&
        openingQty[milk.id].trim() !== '')
      .map((milk) => ({
        business_date: date,
        milk_type_id: milk.id,
        qty: Number(openingQty[milk.id]),
      }))

    if (entries.length === 0) {
      setOpeningMessage('Enter at least one milk quantity.')
      return
    }

    if (entries.some((entry) =>
      !Number.isFinite(entry.qty) || entry.qty < 0
    )) {
      setOpeningMessage('Enter valid quantities. Negative values are not allowed.')
      return
    }

    setSavingOpening(true)
    setOpeningMessage('')
    setError('')

    try {
      const { data: authData, error: authError } =
        await supabase.auth.getUser()

      if (authError) throw authError
      if (!authData.user) throw new Error('Please login again.')

      const { error: saveError } = await supabase
        .from('daily_opening_stock')
        .upsert(entries, {
          onConflict: 'business_date,milk_type_id',
        })

      if (saveError) throw saveError

      setOpeningMessage('Opening stock saved successfully.')
      await loadDashboard()
    } catch (err) {
      setOpeningMessage(
        err instanceof Error ? err.message : 'Unable to save opening stock.'
      )
    } finally {
      setSavingOpening(false)
    }
  }

  useEffect(() => {
    const d = new Date()
"""
assert old in s, "Effect location not found"
s = s.replace(old, new, 1)

old = """        ) : (
          <>
            <div className="mt-6 flex flex-wrap items-center justify-between gap-2">
"""
new = """        ) : (
          <>
            <section className="mt-6 rounded-xl border border-slate-200 bg-white p-4 shadow-sm">
              <h2 className="text-lg font-bold">Opening Stock Entry</h2>
              <p className="mt-1 text-sm text-slate-500">
                Enter starting milk quantity for {date}.
              </p>

              <div className="mt-4 grid grid-cols-1 gap-3 sm:grid-cols-2">
                {milks.map((milk) => (
                  <label key={milk.id} className="block">
                    <span className="mb-1 block text-sm font-medium">
                      {milk.name} (Litres)
                    </span>
                    <input
                      type="number"
                      min="0"
                      step="0.01"
                      value={openingQty[milk.id] ?? ''}
                      onChange={(e) => {
                        setOpeningQty((current) => ({
                          ...current,
                          [milk.id]: e.target.value,
                        }))
                        setOpeningMessage('')
                      }}
                      placeholder="Enter litres"
                      className="w-full rounded-lg border border-slate-300 px-3 py-2"
                    />
                  </label>
                ))}
              </div>

              <div className="mt-4 flex flex-wrap items-center gap-3">
                <button
                  type="button"
                  onClick={saveOpeningStock}
                  disabled={savingOpening || milks.length === 0}
                  className="rounded-lg bg-green-800 px-5 py-2 font-semibold text-white hover:bg-green-900 disabled:opacity-50"
                >
                  {savingOpening ? 'Saving...' : 'Save Opening Stock'}
                </button>
                {openingMessage && (
                  <p className="text-sm text-slate-600">{openingMessage}</p>
                )}
              </div>
            </section>

            <div className="mt-6 flex flex-wrap items-center justify-between gap-2">
"""
assert old in s, "Dashboard content location not found"
s = s.replace(old, new, 1)

p.write_text(s)
print("Opening Stock form added successfully.")
PY

npm run build
cd /root/milk-shop/frontend
npm run start -- --hostname 0.0.0.0
ps aux | grep '[n]ext-server'
ps aux | grep -E 'next-server|next start' | grep -v grep
kill 44844
ps aux | grep '[n]ext-server'
cd /root/milk-shop/frontend
npm run start -- --hostname 0.0.0.0
git status
git add .
git status
git add .
git commit -m "updating"
git push -u origin main
