'use client'

import { useEffect, useMemo, useState } from 'react'
import { useRouter } from 'next/navigation'
import { supabase } from '@/lib/supabase'

type MilkProduct = {
  id: string
  name: string
  price: number
}

type ScheduleType = 'one_day' | 'full_week' | 'selected_days' | 'full_month'

function localDateString(date: Date) {
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

function addDays(dateString: string, days: number) {
  const date = new Date(`${dateString}T12:00:00`)
  date.setDate(date.getDate() + days)
  return localDateString(date)
}

export default function CustomerDashboard() {
  const router = useRouter()

  const [loading, setLoading] = useState(true)
  const [contact, setContact] = useState('Customer')
  const [products, setProducts] = useState<MilkProduct[]>([])
  const [cart, setCart] = useState<Record<string, number>>({})
  const [error, setError] = useState('')

  const [showCart, setShowCart] = useState(false)
  const [showCalendar, setShowCalendar] = useState(false)
  const [showProfile, setShowProfile] = useState(false)
  const [checkoutStep, setCheckoutStep] = useState(0)

  const [scheduleType, setScheduleType] = useState<ScheduleType>('one_day')
  const [startDate, setStartDate] = useState('')
  const [selectedEndDate, setSelectedEndDate] = useState('')
  const [selectedDays, setSelectedDays] = useState<number[]>([0, 1, 2, 3, 4, 5, 6])

  useEffect(() => {
    const today = localDateString(new Date())
    setStartDate(today)
    setSelectedEndDate(addDays(today, 6))
  }, [])

  useEffect(() => {
    let active = true

    async function loadCustomerPage() {
      const { data, error: authError } = await supabase.auth.getUser()

      if (authError || !data.user) {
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

      const today = localDateString(new Date())

      const [{ data: milkTypes, error: milkError }, { data: prices, error: priceError }] =
        await Promise.all([
          supabase
            .from('milk_types')
            .select('id, name')
            .eq('active', true),
          supabase
            .from('milk_prices')
            .select('milk_type_id, sell_price, effective_from')
            .eq('channel', 'online')
            .lte('effective_from', today)
            .order('effective_from', { ascending: false }),
        ])

      if (milkError || priceError) {
        if (active) setError('Unable to load milk products. Please refresh the page.')
      } else {
        const latestPrices = new Map<string, number>()

        for (const price of prices || []) {
          const id = String(price.milk_type_id)
          if (!latestPrices.has(id)) {
            latestPrices.set(id, Number(price.sell_price))
          }
        }

        const availableProducts = (milkTypes || [])
          .filter((milk) => latestPrices.has(String(milk.id)))
          .map((milk) => ({
            id: String(milk.id),
            name: milk.name,
            price: latestPrices.get(String(milk.id))!,
          }))

        if (active) setProducts(availableProducts)
      }

      if (active) {
        setContact(data.user.phone || data.user.email || 'Customer')
        setLoading(false)
      }
    }

    void loadCustomerPage()

    return () => {
      active = false
    }
  }, [router])

  function updateQuantity(id: string, change: number) {
    setCart((current) => {
      const nextQuantity = Math.max(0, (current[id] || 0) + change)
      const updated = { ...current }

      if (nextQuantity === 0) {
        delete updated[id]
      } else {
        updated[id] = nextQuantity
      }

      return updated
    })
  }

  function toggleDay(day: number) {
    setSelectedDays((current) =>
      current.includes(day)
        ? current.filter((item) => item !== day)
        : [...current, day].sort((a, b) => a - b)
    )
  }

  const cartItems = products.filter((product) => (cart[product.id] || 0) > 0)

  const totalLitres = cartItems.reduce(
    (sum, product) => sum + cart[product.id],
    0
  )

  const dailyAmount = cartItems.reduce(
    (sum, product) => sum + product.price * cart[product.id],
    0
  )

  const scheduleEndDate = useMemo(() => {
    if (scheduleType === 'one_day') return startDate
    if (scheduleType === 'full_week') return addDays(startDate, 6)

    if (scheduleType === 'full_month') {
      const date = new Date(`${startDate}T12:00:00`)
      const lastDay = new Date(date.getFullYear(), date.getMonth() + 1, 0)
      return localDateString(lastDay)
    }

    return selectedEndDate
  }, [scheduleType, startDate, selectedEndDate])

  const deliveryCount = useMemo(() => {
    if (!startDate || !scheduleEndDate || scheduleEndDate < startDate) return 0

    const start = new Date(`${startDate}T12:00:00`)
    const end = new Date(`${scheduleEndDate}T12:00:00`)
    let count = 0

    for (
      const date = new Date(start);
      date <= end;
      date.setDate(date.getDate() + 1)
    ) {
      if (scheduleType === 'selected_days') {
        if (selectedDays.includes(date.getDay())) count++
      } else {
        count++
      }
    }

    return count
  }, [startDate, scheduleEndDate, scheduleType, selectedDays])

  const estimatedTotal = dailyAmount * deliveryCount

  async function handleLogout() {
    await supabase.auth.signOut()
    router.replace('/')
  }

  if (loading) {
    return (
      <main className="flex min-h-screen items-center justify-center bg-green-50 text-green-900">
        Loading your milk shop...
      </main>
    )
  }

  return (
    <main className="min-h-screen bg-green-50 text-slate-800">
      <header className="sticky top-0 z-30 bg-green-900 px-4 py-3 text-white shadow-md">
        <div className="mx-auto flex max-w-5xl items-center justify-between gap-2">
          <div>
            <h1 className="text-lg font-bold sm:text-xl">🥛 Smart Milk Shop</h1>
            <p className="text-xs text-green-100">Fresh milk, delivered daily</p>
          </div>

          <div className="flex items-center gap-2">
            <div className="relative">
              <button
                onClick={() => {
                  setShowCart(!showCart)
                  setShowCalendar(false)
                  setShowProfile(false)
                }}
                className="rounded-xl bg-white/15 px-3 py-2 text-sm font-semibold hover:bg-white/25"
                aria-label="Open cart"
              >
                🛒 <span className="hidden sm:inline">Cart</span>
                <span className="ml-1 rounded-full bg-white px-2 py-0.5 text-xs text-green-900">
                  {totalLitres} L
                </span>
              </button>

              {showCart && (
                <div className="absolute right-0 top-12 z-40 w-72 max-w-[90vw] rounded-xl border border-slate-200 bg-white p-4 text-slate-800 shadow-xl">
                  <div className="flex items-center justify-between">
                    <h3 className="font-bold text-green-900">Your Cart</h3>
                    <button onClick={() => setShowCart(false)} className="text-xl text-slate-500">×</button>
                  </div>

                  {cartItems.length === 0 ? (
                    <p className="py-5 text-sm text-slate-500">Your cart is empty. Add milk to get started.</p>
                  ) : (
                    <>
                      <div className="mt-3 max-h-52 space-y-3 overflow-y-auto">
                        {cartItems.map((product) => (
                          <div key={product.id} className="flex items-center justify-between gap-2 border-b pb-2 text-sm">
                            <div>
                              <p className="font-semibold">{product.name}</p>
                              <p className="text-xs text-slate-500">₹{product.price} / litre</p>
                            </div>
                            <div className="flex items-center gap-2">
                              <button onClick={() => updateQuantity(product.id, -1)} className="h-7 w-7 rounded border border-green-700 text-green-800">−</button>
                              <span className="min-w-5 text-center font-semibold">{cart[product.id]}</span>
                              <button onClick={() => updateQuantity(product.id, 1)} className="h-7 w-7 rounded bg-green-800 text-white">+</button>
                            </div>
                          </div>
                        ))}
                      </div>
                      <div className="mt-3 flex justify-between text-sm">
                        <span>Daily quantity</span>
                        <strong>{totalLitres} L</strong>
                      </div>
                      <div className="mt-2 flex justify-between font-bold text-green-900">
                        <span>Daily amount</span>
                        <span>₹{dailyAmount.toFixed(2)}</span>
                      </div>
                      <p className="mt-3 text-xs text-slate-500">Schedule total is shown in the calendar panel.</p>
                    </>
                  )}
                </div>
              )}
            </div>

            <div className="relative">
              <button
                onClick={() => {
                  setShowCalendar(!showCalendar)
                  setShowCart(false)
                  setShowProfile(false)
                }}
                className="rounded-xl bg-white/15 px-3 py-2 text-sm font-semibold hover:bg-white/25"
              >
                📅 <span className="hidden sm:inline">Schedule</span>
              </button>
            </div>

            <div className="relative">
              <button
                onClick={() => {
                  setShowProfile(!showProfile)
                  setShowCart(false)
                  setShowCalendar(false)
                }}
                className="rounded-xl bg-white/15 px-3 py-2 text-sm font-semibold hover:bg-white/25"
              >
                👤 <span className="hidden sm:inline">Profile</span>
              </button>

              {showProfile && (
                <div className="absolute right-0 top-12 z-40 w-64 max-w-[90vw] rounded-xl border border-slate-200 bg-white p-4 text-slate-800 shadow-xl">
                  <p className="text-xs text-slate-500">Logged in as</p>
                  <p className="mt-1 break-all text-sm font-semibold">{contact}</p>
                  <div className="my-3 border-t border-slate-100" />
                  <button
                    onClick={handleLogout}
                    className="w-full rounded-lg bg-red-50 px-4 py-2 text-left text-sm font-semibold text-red-700 hover:bg-red-100"
                  >
                    ↪ Logout
                  </button>
                </div>
              )}
            </div>
          </div>
        </div>

        {showCalendar && (
          <div className="mx-auto mt-3 max-w-5xl rounded-xl bg-white p-4 text-slate-800 shadow-xl sm:p-5">
            <div className="flex items-center justify-between">
              <h2 className="font-bold text-green-900">📅 Delivery Schedule</h2>
              <button onClick={() => setShowCalendar(false)} className="text-xl text-slate-500">×</button>
            </div>

            <div className="mt-4 grid grid-cols-2 gap-2 sm:grid-cols-4">
              {([
                ['one_day', 'One day'],
                ['full_week', 'Full week'],
                ['selected_days', 'Selected days'],
                ['full_month', 'Entire month'],
              ] as [ScheduleType, string][]).map(([value, label]) => (
                <button
                  key={value}
                  onClick={() => setScheduleType(value)}
                  className={`rounded-lg border px-3 py-3 text-sm font-semibold ${
                    scheduleType === value
                      ? 'border-green-800 bg-green-800 text-white'
                      : 'border-green-200 bg-green-50 text-green-900'
                  }`}
                >
                  {label}
                </button>
              ))}
            </div>

            <div className="mt-4 grid gap-3 sm:grid-cols-2">
              <label className="text-sm font-medium text-slate-700">
                {scheduleType === 'full_month' ? 'Choose a date in the month' : 'Start date'}
                <input
                  type="date"
                  min={localDateString(new Date())}
                  value={startDate}
                  onChange={(event) => {
                    setStartDate(event.target.value)
                    if (scheduleType === 'selected_days') {
                      setSelectedEndDate(addDays(event.target.value, 6))
                    }
                  }}
                  className="mt-1 w-full rounded-lg border border-slate-300 p-2"
                />
              </label>

              {scheduleType === 'selected_days' && (
                <label className="text-sm font-medium text-slate-700">
                  End date
                  <input
                    type="date"
                    min={startDate}
                    value={selectedEndDate}
                    onChange={(event) => setSelectedEndDate(event.target.value)}
                    className="mt-1 w-full rounded-lg border border-slate-300 p-2"
                  />
                </label>
              )}
            </div>

            {scheduleType === 'selected_days' && (
              <div className="mt-4">
                <p className="mb-2 text-sm font-semibold">Choose delivery days</p>
                <div className="flex flex-wrap gap-2">
                  {['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map((day, index) => (
                    <button
                      key={day}
                      onClick={() => toggleDay(index)}
                      className={`rounded-lg border px-3 py-2 text-sm font-semibold ${
                        selectedDays.includes(index)
                          ? 'border-green-800 bg-green-800 text-white'
                          : 'border-slate-300 bg-white text-slate-700'
                      }`}
                    >
                      {day}
                    </button>
                  ))}
                </div>
              </div>
            )}

            <div className="mt-4 rounded-xl bg-green-50 p-4">
              <div className="flex justify-between gap-3 text-sm">
                <span>Delivery period</span>
                <strong>{startDate} to {scheduleEndDate}</strong>
              </div>
              <div className="mt-2 flex justify-between text-sm">
                <span>Delivery days</span>
                <strong>{deliveryCount}</strong>
              </div>
              <div className="mt-2 flex justify-between text-sm">
                <span>Milk per delivery day</span>
                <strong>{totalLitres} L</strong>
              </div>
              <div className="mt-3 flex justify-between border-t border-green-200 pt-3 font-bold text-green-900">
                <span>Estimated schedule total</span>
                <span>₹{estimatedTotal.toFixed(2)}</span>
              </div>
              <p className="mt-2 text-xs text-slate-500">
                Quantity is delivered on each selected day. This is an estimate using current milk prices.
              </p>
            </div>

            {scheduleType === 'selected_days' && selectedDays.length === 0 && (
              <p className="mt-2 text-sm text-red-600">Please select at least one delivery day.</p>
            )}
            {scheduleType === 'selected_days' && selectedEndDate < startDate && (
              <p className="mt-2 text-sm text-red-600">End date must be on or after start date.</p>
            )}

            <button
              onClick={() => {
                if (cartItems.length === 0) {
                  alert('Please add milk to your cart first.')
                  return
                }
                if (scheduleType === 'selected_days' && selectedDays.length === 0) {
                  alert('Please select at least one delivery day.')
                  return
                }
                if (scheduleType === 'selected_days' && selectedEndDate < startDate) {
                  alert('End date must be on or after start date.')
                  return
                }
                setShowCalendar(false)
                setCheckoutStep(1)
              }}
              disabled={cartItems.length === 0 || deliveryCount === 0}
              className="mt-4 w-full rounded-xl bg-green-800 px-4 py-3 font-semibold text-white disabled:cursor-not-allowed disabled:bg-slate-300"
            >
              Continue to Address →
            </button>
          </div>
        )}
      </header>

      {checkoutStep === 1 && (
        <section className="mx-auto max-w-5xl p-5 sm:p-8">
          <div className="rounded-2xl bg-white p-6 shadow-sm">
            <button
              onClick={() => setCheckoutStep(0)}
              className="mb-4 rounded-lg border border-green-700 px-3 py-2 text-sm font-semibold text-green-800"
            >
              ← Back to Shop
            </button>
            <h2 className="text-xl font-bold text-green-900">Checkout – Delivery Address</h2>
            <p className="mt-2 text-sm text-slate-600">
              Next we will add address selection and order placement.
            </p>
            <div className="mt-5 rounded-xl bg-green-50 p-4">
              <h3 className="font-semibold text-green-900">Order summary</h3>
              <p className="mt-2 text-sm">Schedule: {scheduleType.replace('_', ' ')}</p>
              <p className="mt-1 text-sm">Delivery: {startDate} to {scheduleEndDate}</p>
              <p className="mt-1 text-sm">Delivery days: {deliveryCount}</p>
              <p className="mt-1 text-sm">Daily quantity: {totalLitres} L</p>
              <p className="mt-1 text-sm">Daily amount: ₹{dailyAmount.toFixed(2)}</p>
              <p className="mt-3 border-t border-green-200 pt-3 font-bold text-green-900">
                Estimated total: ₹{estimatedTotal.toFixed(2)}
              </p>
            </div>
          </div>
        </section>
      )}

      {checkoutStep === 0 && (
      <section className="mx-auto max-w-5xl p-5 sm:p-8">
        <div className="rounded-2xl bg-white p-6 shadow-sm">
          <p className="text-sm text-slate-500">Welcome</p>
          <h2 className="mt-1 text-2xl font-bold text-green-900">
            Fresh milk for your family 🥛
          </h2>
          <p className="mt-2 text-sm text-slate-600">Account: {contact}</p>
        </div>

        {error && (
          <p className="mt-5 rounded-lg bg-red-50 p-4 text-sm text-red-700">{error}</p>
        )}

        <div className="mt-8">
          <h2 className="text-xl font-bold text-green-900">Choose Your Milk</h2>
          <p className="mt-1 text-sm text-slate-500">
            Select milk and add the required litres for each delivery day.
          </p>
        </div>

        {!error && products.length === 0 && (
          <p className="mt-4 rounded-lg bg-white p-5 text-sm text-slate-600">
            No milk products are currently available.
          </p>
        )}

        <div className="mt-5 grid gap-5 sm:grid-cols-2">
          {products.map((product) => (
            <div key={product.id} className="rounded-2xl border border-green-100 bg-white p-5 shadow-sm">
              <div className="flex items-center justify-between">
                <span className="text-4xl">🥛</span>
                <span className="rounded-full bg-green-100 px-3 py-1 text-xs font-semibold text-green-800">
                  Fresh milk
                </span>
              </div>

              <h3 className="mt-4 text-lg font-bold text-green-900">{product.name}</h3>
              <p className="mt-1 text-xl font-bold text-slate-800">
                ₹{product.price}
                <span className="text-sm font-normal text-slate-500"> / litre</span>
              </p>

              <div className="mt-5 flex items-center justify-between">
                <span className="text-sm font-medium text-slate-600">Daily quantity (litres)</span>
                <div className="flex items-center gap-4">
                  <button
                    onClick={() => updateQuantity(product.id, -1)}
                    className="h-9 w-9 rounded-lg border border-green-700 text-lg font-bold text-green-800"
                    aria-label={`Remove one litre of ${product.name}`}
                  >
                    −
                  </button>
                  <span className="min-w-5 text-center font-bold">{cart[product.id] || 0}</span>
                  <button
                    onClick={() => updateQuantity(product.id, 1)}
                    className="h-9 w-9 rounded-lg bg-green-800 text-lg font-bold text-white"
                    aria-label={`Add one litre of ${product.name}`}
                  >
                    +
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>

        <div className="mt-6 rounded-xl bg-white p-4 text-sm text-slate-600 shadow-sm">
          <p><strong>Daily quantity:</strong> {totalLitres} L</p>
          <p className="mt-1"><strong>Daily amount:</strong> ₹{dailyAmount.toFixed(2)}</p>
          <p className="mt-1"><strong>Selected schedule total:</strong> ₹{estimatedTotal.toFixed(2)}</p>
          <p className="mt-3 text-xs text-slate-500">
            Cart and schedule are currently for preview. Address and order checkout will be connected next.
          </p>
        </div>
      </section>
      )}
    </main>
  )
}
