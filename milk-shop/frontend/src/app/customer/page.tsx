'use client'

import { useEffect, useState } from 'react'
import { useRouter } from 'next/navigation'
import { supabase } from '@/lib/supabase'

export default function CustomerDashboard() {
  const router = useRouter()
  const [loading, setLoading] = useState(true)
  const [contact, setContact] = useState('Customer')

  useEffect(() => {
    let active = true

    async function checkCustomerAccess() {
      const { data, error } = await supabase.auth.getUser()

      if (error || !data.user) {
        router.replace('/')
        return
      }

      const { data: profile, error: profileError } = await supabase
        .from('profiles')
        .select('role')
        .eq('id', data.user.id)
        .maybeSingle()

      if (profileError || profile?.role !== 'customer') {
        await supabase.auth.signOut()
        router.replace('/')
        return
      }

      if (active) {
        setContact(data.user.phone || data.user.email || 'Customer')
        setLoading(false)
      }
    }

    void checkCustomerAccess()

    return () => {
      active = false
    }
  }, [router])

  async function handleLogout() {
    await supabase.auth.signOut()
    router.replace('/')
  }

  if (loading) {
    return (
      <main className="flex min-h-screen items-center justify-center bg-green-50 text-green-900">
        Checking customer account...
      </main>
    )
  }

  return (
    <main className="min-h-screen bg-green-50 text-slate-800">
      <header className="flex flex-wrap items-center justify-between gap-3 bg-green-900 px-5 py-4 text-white">
        <div>
          <h1 className="text-xl font-bold">🥛 Smart Milk Shop</h1>
          <p className="text-sm text-green-100">Customer Dashboard</p>
        </div>
        <button
          onClick={handleLogout}
          className="rounded-lg bg-white px-4 py-2 text-sm font-semibold text-green-900"
        >
          Logout
        </button>
      </header>

      <section className="mx-auto max-w-5xl p-5 sm:p-8">
        <div className="rounded-2xl bg-white p-6 shadow-sm">
          <p className="text-sm text-slate-500">Welcome back</p>
          <h2 className="mt-1 text-2xl font-bold text-green-900">
            Hello, Customer!
          </h2>
          <p className="mt-2 text-sm text-slate-600">
            Login account: {contact}
          </p>
        </div>

        <div className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {[
            ['🥛', 'Order Milk', 'Place your daily milk order.'],
            ['📅', 'Monthly Subscription', 'Manage your monthly milk plan.'],
            ['🚚', 'Delivery Status', 'Check your delivery updates.'],
            ['💳', 'Payment History', 'View payments and pending amounts.'],
            ['📋', 'My Orders', 'View your previous milk orders.'],
            ['👤', 'My Profile', 'Manage your contact and delivery details.'],
          ].map(([icon, title, description]) => (
            <div
              key={title}
              className="rounded-2xl border border-green-100 bg-white p-5 shadow-sm"
            >
              <div className="text-3xl">{icon}</div>
              <h3 className="mt-3 font-bold text-green-900">{title}</h3>
              <p className="mt-1 text-sm text-slate-500">{description}</p>
              <p className="mt-4 text-xs font-semibold text-amber-700">
                Feature setup pending
              </p>
            </div>
          ))}
        </div>
      </section>
    </main>
  )
}
