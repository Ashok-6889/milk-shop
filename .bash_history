    setEditingAddressId('')""",
"Reset GPS state"
)

# Restore saved coordinates while editing
replace_once(
'''                                  pincode: address.pincode,
                                })
                                setEditingAddressId(address.id)''',
'''                                  pincode: address.pincode,
                                })
                                setSelectedLocation({
                                  latitude: address.latitude ?? null,
                                  longitude: address.longitude ?? null,
                                })
                                setEditingAddressId(address.id)''',
"Edit address coordinates"
)

# Add GPS and coordinate controls in address form
replace_once(
'''                  {([
                    ['recipient_name', 'Recipient name'],''',
'''                  <div className="rounded-xl border border-green-200 bg-green-50 p-3">
                    <p className="font-semibold text-green-900">📍 Exact Delivery Location</p>
                    <p className="mt-1 text-xs text-slate-600">
                      Use GPS or enter coordinates copied from your Google Maps pin.
                    </p>
                    <button
                      type="button"
                      onClick={() => {
                        if (!navigator.geolocation) {
                          setAddressError('GPS location is not supported by this browser.')
                          return
                        }
                        setAddressError('')
                        navigator.geolocation.getCurrentPosition(
                          (position) => setSelectedLocation({
                            latitude: position.coords.latitude,
                            longitude: position.coords.longitude,
                          }),
                          (error) => setAddressError(
                            error.code === 1
                              ? 'Location permission denied. Allow location access and try again.'
                              : 'Unable to get your location. Please try again.'
                          ),
                          { enableHighAccuracy: true, timeout: 20000, maximumAge: 0 }
                        )
                      }}
                      className="mt-3 w-full rounded-lg bg-green-800 px-3 py-3 text-sm font-semibold text-white"
                    >
                      📍 Use Current Location
                    </button>
                    <div className="mt-3 grid grid-cols-2 gap-2">
                      <label className="text-xs font-medium text-slate-700">
                        Latitude
                        <input
                          type="number"
                          step="any"
                          value={selectedLocation.latitude ?? ''}
                          onChange={(e) => setSelectedLocation((current) => ({
                            ...current,
                            latitude: e.target.value === '' ? null : Number(e.target.value),
                          }))}
                          placeholder="Latitude"
                          className="mt-1 w-full rounded-lg border border-slate-300 bg-white p-2 text-sm"
                        />
                      </label>
                      <label className="text-xs font-medium text-slate-700">
                        Longitude
                        <input
                          type="number"
                          step="any"
                          value={selectedLocation.longitude ?? ''}
                          onChange={(e) => setSelectedLocation((current) => ({
                            ...current,
                            longitude: e.target.value === '' ? null : Number(e.target.value),
                          }))}
                          placeholder="Longitude"
                          className="mt-1 w-full rounded-lg border border-slate-300 bg-white p-2 text-sm"
                        />
                      </label>
                    </div>
                    {selectedLocation.latitude !== null && selectedLocation.longitude !== null && (
                      <a
                        href={`https://www.google.com/maps?q=${selectedLocation.latitude},${selectedLocation.longitude}`}
                        target="_blank"
                        rel="noreferrer"
                        className="mt-3 inline-block text-sm font-semibold text-green-900 underline"
                      >
                        Open selected pin in Google Maps
                      </a>
                    )}
                  </div>

                  {([
                    ['recipient_name', 'Recipient name'],''',
"GPS form controls"
)

p.write_text(s)
print("SUCCESS: Customer GPS capture and coordinate saving added.")
print("Latitude/longitude included in address queries:", "latitude, longitude, is_default" in s)
PY

python3 /tmp/add_customer_gps.py
npm run build
cd /root/milk-shop/frontend
echo "===== ADDRESS TYPE & STATE ====="
grep -n -A 35 -B 5 "type CustomerAddress\|addressForm\|editingAddressId" src/app/customer/page.tsx
echo "===== ADDRESS LOAD & SAVE ====="
grep -n -A 75 -B 8 "customer_addresses\|handleSaveAddress" src/app/customer/page.tsx
echo "===== ADDRESS FORM UI ====="
grep -n -A 100 -B 10 "Recipient name" src/app/customer/page.tsx
cd /root/milk-shop/frontend
echo "===== EDIT ADDRESS HANDLER ====="
grep -n -A 45 -B 12 "setEditingAddressId" src/app/customer/page.tsx
echo "===== SAVED ADDRESS DISPLAY ====="
grep -n -A 55 -B 8 "address.recipient_name" src/app/customer/page.tsx
echo "===== ADMIN ORDER ADDRESS / MAP ====="
grep -n -A 35 -B 12 "Open delivery location\|address_id\|customer_addresses" src/app/dashboard/page.tsx
cd /root/milk-shop/frontend
echo "===== CUSTOMER LOCATION LINK ====="
sed -n '1130,1178p' src/app/customer/page.tsx
echo "===== ADMIN MAP QUERY ====="
grep -n -B 8 -A 8 "const mapQuery\|mapQuery =" src/app/dashboard/page.tsx
cd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-page-location-backup.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

old1 = """                            {' '}{address.city}, {address.state} - {address.pincode}
                          </p>
                        </div>"""

new1 = """                            {' '}{address.city}, {address.state} - {address.pincode}
                          </p>
                          {address.latitude != null && address.longitude != null && (
                            <a
                              href={`https://www.google.com/maps?q=${address.latitude},${address.longitude}`}
                              target="_blank"
                              rel="noreferrer"
                              className="mt-2 inline-block text-xs font-semibold text-green-800 underline"
                            >
                              📍 View Exact Location in Google Maps
                            </a>
                          )}
                        </div>"""

old2 = """                          <p>{address.city}, {address.state} - {address.pincode}</p>
                        </div>"""

new2 = """                          <p>{address.city}, {address.state} - {address.pincode}</p>
                          {address.latitude != null && address.longitude != null && (
                            <a
                              href={`https://www.google.com/maps?q=${address.latitude},${address.longitude}`}
                              target="_blank"
                              rel="noreferrer"
                              className="mt-1 inline-block text-xs font-semibold text-green-800 underline"
                            >
                              📍 View Exact Location in Google Maps
                            </a>
                          )}
                        </div>"""

if s.count(old1) != 1:
    raise SystemExit(f"Profile address anchor count mismatch: {s.count(old1)}")
if s.count(old2) != 1:
    raise SystemExit(f"Checkout address anchor count mismatch: {s.count(old2)}")

s = s.replace(old1, new1, 1).replace(old2, new2, 1)
p.write_text(s)
print("SUCCESS: Added exact Google Maps links to Profile and Checkout addresses.")
PY

npm run build
cd /root/milk-shop/frontend
PID=$(sudo ss -ltnp | grep ':3000' | grep -oP 'pid=\K[0-9]+' | head -1)
if [ -n "$PID" ]; then sudo kill "$PID"; fi
nohup npm run start -- --hostname 0.0.0.0 > next.log 2>&1 &
sleep 3
tail -15 next.log
cd /root/milk-shop/frontend
sed -n '1090,1145p' src/app/customer/page.tsx
cd /root/milk-shop/frontend
sed -n '1135,1185p' src/app/customer/page.tsx
cd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-page-location-backup2.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

old = """                      onClick={() => {
                        if (!navigator.geolocation) {
                          setAddressError('GPS location is not supported by this browser.')
                          return
                        }
                        setAddressError('')
                        navigator.geolocation.getCurrentPosition(
                          (position) => setSelectedLocation({
                            latitude: position.coords.latitude,
                            longitude: position.coords.longitude,
                          }),
                          (error) => setAddressError(
                            error.code === 1
                              ? 'Location permission denied. Allow location access and try again.'
                              : 'Unable to get your location. Please try again.'
                          ),
                          { enableHighAccuracy: true, timeout: 20000, maximumAge: 0 }
                        )
                      }}"""

new = """                      onClick={() => {
                        setAddressError('')
                        const mapSearch = [
                          addressForm.house_no, addressForm.street,
                          addressForm.area, addressForm.landmark,
                          addressForm.city, addressForm.state, addressForm.pincode,
                        ].filter(Boolean).join(', ')
                        window.open(
                          `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(mapSearch || 'Select delivery location')}`,
                          '_blank',
                          'noopener,noreferrer'
                        )
                      }}"""

if s.count(old) != 1:
    raise SystemExit(f"GPS button anchor mismatch: {s.count(old)}")

anchor = """                    </div>
                    {selectedLocation.latitude !== null && selectedLocation.longitude !== null && ("""

insert = r"""                    </div>
                    <label className="mt-3 block text-xs font-medium text-slate-700">
                      Paste Google Maps link or coordinates
                      <input
                        type="text"
                        placeholder="Paste map link or 17.4486, 78.3908"
                        onChange={(e) => {
                          const value = e.target.value.trim()
                          const patterns = [
                            /@(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)/,
                            /!3d(-?\d+(?:\.\d+)?)!4d(-?\d+(?:\.\d+)?)/,
                            /[?&](?:q|query)=(-?\d+(?:\.\d+)?)(?:%2C|,|%2c)(-?\d+(?:\.\d+)?)/i,
                            /^\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*$/,
                          ]
                          for (const pattern of patterns) {
                            const match = value.match(pattern)
                            if (match) {
                              const latitude = Number(match[1])
                              const longitude = Number(match[2])
                              if (latitude >= -90 && latitude <= 90 && longitude >= -180 && longitude <= 180) {
                                setSelectedLocation({ latitude, longitude })
                                setAddressError('')
                                return
                              }
                            }
                          }
                        }}
                        className="mt-1 w-full rounded-lg border border-slate-300 bg-white p-2 text-sm"
                      />
                    </label>
                    <p className="mt-1 text-xs text-slate-500">
                      Maps lo location select chesi, share/copy chesina link ikkada paste cheyyandi.
                    </p>
                    {selectedLocation.latitude !== null && selectedLocation.longitude !== null && ("""

if s.count(anchor) != 1:
    raise SystemExit(f"Coordinates insertion anchor mismatch: {s.count(anchor)}")

s = s.replace(old, new, 1).replace(anchor, insert, 1)
p.write_text(s)
print("SUCCESS: Google Maps picker and paste-link support added.")
PY

npm run build
cd /root/milk-shop/frontend
PID=$(sudo ss -ltnp | grep ':3000' | grep -oP 'pid=\K[0-9]+' | head -1)
if [ -n "$PID" ]; then sudo kill "$PID"; fi
nohup npm run start -- --hostname 0.0.0.0 > next.log 2>&1 &
sleep 3
tail -15 next.log
cd /root/milk-shop/frontend
echo "===== MAP LIBRARIES ====="
npm ls leaflet react-leaflet --depth=0 2>/dev/null
echo "===== CUSTOMER PAGE IMPORTS ====="
sed -n '1,45p' src/app/customer/page.tsx
cd /root/milk-shop/frontend
npm install leaflet react-leaflet
npm install -D @types/leaflet
cd /root/milk-shop/frontend
echo "===== ADDRESS FORM STATE ====="
grep -n -B 5 -A 28 "const \\[addressForm\\|setAddressForm" src/app/customer/page.tsx | head -75
echo "===== MAP SECTION ====="
sed -n '1110,1205p' src/app/customer/page.tsx
echo "===== GLOBAL CSS ====="
ls src/app/globals.css
cd /root/milk-shop/frontend
sed -n '1,30p' src/app/globals.css
sed -n '1,15p' src/app/customer/page.tsx
sed -n '100,130p' src/app/customer/page.tsx
sed -n '1115,1215p' src/app/customer/page.tsx
cd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-page-before-map.tsx
cp src/app/globals.css /tmp/globals-before-map.css
mkdir -p src/components
cat > src/components/LocationPicker.tsx <<'EOF'
'use client'

import { useEffect, useMemo, useState } from 'react'
import { MapContainer, TileLayer, Marker, useMap, useMapEvents } from 'react-leaflet'
import L from 'leaflet'
import 'leaflet/dist/leaflet.css'

type Props = {
  latitude: number | null
  longitude: number | null
  onSelect: (latitude: number, longitude: number, address?: Record<string, string>) => void
}

const defaultCenter: [number, number] = [17.4486, 78.3908]

const redPin = L.divIcon({
  className: '',
  html: '<div style="width:28px;height:28px;background:#dc2626;border:3px solid white;border-radius:50% 50% 50% 0;transform:rotate(-45deg);box-shadow:0 2px 7px #555"></div>',
  iconSize: [28, 28],
  iconAnchor: [14, 28],
})

function MapClick({ onSelect }: { onSelect: (lat: number, lng: number) => void }) {
  useMapEvents({
    click(event) {
      onSelect(event.latlng.lat, event.latlng.lng)
    },
  })
  return null
}

function MapCenter({ position }: { position: [number, number] }) {
  const map = useMap()
  useEffect(() => {
    map.setView(position, 17)
  }, [map, position])
  return null
}

export default function LocationPicker({ latitude, longitude, onSelect }: Props) {
  const [position, setPosition] = useState<[number, number]>(
    latitude != null && longitude != null ? [latitude, longitude] : defaultCenter
  )

  useEffect(() => {
    if (latitude != null && longitude != null) {
      setPosition([latitude, longitude])
    }
  }, [latitude, longitude])

  useEffect(() => {
    if (latitude == null || longitude == null) return

    const controller = new AbortController()
    const timer = window.setTimeout(async () => {
      try {
        const response = await fetch(
          `https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${latitude}&lon=${longitude}&addressdetails=1`,
          { signal: controller.signal }
        )
        if (!response.ok) return
        const result = await response.json()
        onSelect(latitude, longitude, result.address || {})
      } catch {
        // Keep the selected coordinates even if address lookup is unavailable.
      }
    }, 500)

    return () => {
      window.clearTimeout(timer)
      controller.abort()
    }
  }, [latitude, longitude])

  const markerPosition = useMemo(() => position, [position])

  function selectPoint(lat: number, lng: number) {
    setPosition([lat, lng])
    onSelect(lat, lng)
  }

  return (
    <div className="mt-3 overflow-hidden rounded-xl border border-slate-300">
      <div className="bg-white px-3 py-2 text-sm font-semibold text-slate-800">
        📍 Select your delivery point
      </div>
      <MapContainer
        center={position}
        zoom={15}
        scrollWheelZoom
        style={{ height: 350, width: '100%' }}
      >
        <TileLayer
          attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
          url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
        />
        <MapCenter position={markerPosition} />
        <MapClick onSelect={selectPoint} />
        <Marker
          position={markerPosition}
          icon={redPin}
          draggable
          eventHandlers={{
            dragend(event) {
              const point = event.target.getLatLng()
              selectPoint(point.lat, point.lng)
            },
          }}
        />
      </MapContainer>
      <p className="bg-white px-3 py-2 text-xs text-slate-600">
        Map meeda tap cheyyandi or red pin drag chesi exact house location select cheyyandi.
      </p>
    </div>
  )
}
EOF

python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

if "LocationPicker" in s:
    raise SystemExit("LocationPicker import already exists; stopping to avoid duplicate changes.")

s = s.replace(
    "import { useRouter } from 'next/navigation'",
    "import { useRouter } from 'next/navigation'\nimport dynamic from 'next/dynamic'\n\nconst LocationPicker = dynamic(() => import('@/components/LocationPicker'), { ssr: false })",
    1
)

anchor = '                    <div className="mt-3 grid grid-cols-2 gap-2">'
if s.count(anchor) != 1:
    raise SystemExit(f"Map insertion anchor count mismatch: {s.count(anchor)}")

map_code = '''                    <LocationPicker
                      latitude={selectedLocation.latitude}
                      longitude={selectedLocation.longitude}
                      onSelect={(latitude, longitude, address) => {
                        setSelectedLocation({ latitude, longitude })
                        if (address) {
                          setAddressForm((current) => ({
                            ...current,
                            house_no: address.house_number || current.house_no,
                            street: address.road || address.pedestrian || current.street,
                            area: address.neighbourhood || address.suburb || address.residential || current.area,
                            city: address.city || address.town || address.village || address.city_district || current.city,
                            state: address.state || current.state,
                            pincode: address.postcode || current.pincode,
                          }))
                        }
                      }}
                    />
'''
s = s.replace(anchor, map_code + anchor, 1)
p.write_text(s)

css = Path("src/app/globals.css")
c = css.read_text()
if '@import "leaflet/dist/leaflet.css";' not in c:
    c = c.replace('@import "tailwindcss";', '@import "tailwindcss";\n@import "leaflet/dist/leaflet.css";', 1)
css.write_text(c)

print("SUCCESS: Interactive map integrated into customer address form.")
PY

npm run build
cd /root/milk-shop/frontend
PID=$(sudo ss -ltnp | grep ':3000' | grep -oP 'pid=\K[0-9]+' | head -1)
if [ -n "$PID" ]; then sudo kill "$PID"; fi
nohup npm run start -- --hostname 0.0.0.0 > next.log 2>&1 &
sleep 4
tail -20 next.log
cd /root/milk-shop/frontend
grep -n -B 8 -A 20 "Welcome\|Fresh milk for your family\|Account:" src/app/customer/page.tsx
cd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-before-shop-heading.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

old = '''        <div className="rounded-2xl bg-white p-6 shadow-sm">
          <p className="text-sm text-slate-500">Welcome</p>
          <h2 className="mt-1 text-2xl font-bold text-green-900">
            Fresh milk for your family 🥛
          </h2>
          <p className="mt-2 text-sm text-slate-600">Account: {contact}</p>
        </div>'''

new = '''        <div className="rounded-2xl bg-white p-6 shadow-sm">
          <h1 className="text-2xl font-bold text-green-900">
            SMART MILK SHOP
          </h1>
          <p className="mt-1 text-sm text-slate-600">
            Fresh milk, delivered daily
          </p>
        </div>'''

count = s.count(old)
if count != 1:
    raise SystemExit(f"Expected exactly 1 matching section, found {count}. No changes made.")

p.write_text(s.replace(old, new, 1))
print("Customer heading updated successfully.")
PY

npm run build
cd /root/milk-shop/frontend
PID=$(sudo ss -ltnp | grep ':3000' | grep -oP 'pid=\K[0-9]+' | head -1)
if [ -n "$PID" ]; then sudo kill "$PID"; fi
nohup npm run start -- --hostname 0.0.0.0 > next.log 2>&1 &
sleep 4
tail -15 next.log
cd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-before-remove-heading.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

old = '''        <div className="rounded-2xl bg-white p-6 shadow-sm">
          <h1 className="text-2xl font-bold text-green-900">
            SMART MILK SHOP
          </h1>
          <p className="mt-1 text-sm text-slate-600">
            Fresh milk, delivered daily
          </p>
        </div>

'''

if s.count(old) != 1:
    raise SystemExit("Expected heading card not found exactly once. No changes made.")

p.write_text(s.replace(old, "", 1))
print("Heading card removed.")
PY

npm run build
cd /root/milk-shop/frontend
PID=$(sudo ss -ltnp | grep ':3000' | grep -oP 'pid=\K[0-9]+' | head -1)
if [ -n "$PID" ]; then sudo kill "$PID"; fi
nohup npm run start -- --hostname 0.0.0.0 > next.log 2>&1 &
sleep 4
tail -15 next.log
cd /root/milk-shop/frontend
grep -n -B 10 -A 15 "SMART MILK SHOP\|Fresh milk, delivered daily" src/app/customer/page.tsx
cd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-before-header-title-remove.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

old = '''            <h1 className="text-lg font-extrabold tracking-wide sm:text-2xl">
              SMART MILK SHOP
            </h1>
            <p className="text-xs text-green-100">Fresh milk, delivered daily</p>'''

if s.count(old) != 1:
    raise SystemExit("Expected header title not found exactly once. No changes made.")

p.write_text(s.replace(old, "", 1))
print("Header title and subtitle removed. Task bar preserved.")
PY

npm run build
cd /root/milk-shop/frontend
PID=$(sudo ss -ltnp | grep ':3000' | grep -oP 'pid=\K[0-9]+' | head -1)
if [ -n "$PID" ]; then sudo kill "$PID"; fi
nohup npm run start -- --hostname 0.0.0.0 > next.log 2>&1 &
sleep 4
tail -15 next.log
cd /root/milk-shop/frontend
sed -n '610,665p' src/app/customer/page.tsx
cd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-before-header-details.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

old = '''            className="text-left"
            aria-label="Go to Smart Milk Shop home"
          >

          </button>'''

new = '''            className="text-left"
            aria-label="Go to Smart Milk Shop home"
          >
            <h1 className="text-lg font-extrabold tracking-wide sm:text-2xl">
              SMART MILK SHOP
            </h1>
            <p className="mt-1 text-xs text-green-100">
              Welcome
            </p>
            <p className="text-xs font-semibold text-white">
              Account: {contact || 'Customer'}
            </p>
          </button>'''

if s.count(old) != 1:
    raise SystemExit("Expected empty header title block not found exactly once. No changes made.")

p.write_text(s.replace(old, new, 1))
print("Header title, Welcome and customer account name added.")
PY

npm run buildcd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-before-header-details.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

old = '''            className="text-left"
            aria-label="Go to Smart Milk Shop home"
          >

          </button>'''

new = '''            className="text-left"
            aria-label="Go to Smart Milk Shop home"
          >
            <h1 className="text-lg font-extrabold tracking-wide sm:text-2xl">
              SMART MILK SHOP
            </h1>
            <p className="mt-1 text-xs text-green-100">
              Welcome
            </p>
            <p className="text-xs font-semibold text-white">
              Account: {contact || 'Customer'}
            </p>
          </button>'''

if s.count(old) != 1:
    raise SystemExit("Expected empty header title block not found exactly once. No changes made.")

p.write_text(s.replace(old, new, 1))
print("Header title, Welcome and customer account name added.")
PY

npm run build
cd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-before-header-details.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

old = '''            className="text-left"
            aria-label="Go to Smart Milk Shop home"
          >

          </button>'''

new = '''            className="text-left"
            aria-label="Go to Smart Milk Shop home"
          >
            <h1 className="text-lg font-extrabold tracking-wide sm:text-2xl">
              SMART MILK SHOP
            </h1>
            <p className="mt-1 text-xs text-green-100">
              Welcome
            </p>
            <p className="text-xs font-semibold text-white">
              Account: {contact || 'Customer'}
            </p>
          </button>'''

if s.count(old) != 1:
    raise SystemExit("Expected empty header title block not found exactly once. No changes made.")

p.write_text(s.replace(old, new, 1))
print("Header title, Welcome and customer account name added.")
PY

npm run build
cd /root/milk-shop/frontend
PID=$(sudo ss -ltnp | grep ':3000' | grep -oP 'pid=\K[0-9]+' | head -1)
if [ -n "$PID" ]; then sudo kill "$PID"; fi
nohup npm run start -- --hostname 0.0.0.0 > next.log 2>&1 &
sleep 4
tail -15 next.log
cd /root/milk-shop
git status
git remote -v
git branch --show-current
cd /root/milk-shop
echo "===== GITIGNORE ====="
cat .gitignore 2>/dev/null || echo "No root .gitignore"
echo "===== ENV FILES ====="
find . -type f \( -name ".env" -o -name ".env.local" -o -name "*.pem" -o -name "*.key" \) -not -path "*/node_modules/*" -not -path "*/.git/*"
echo "===== PROJECT FILES ====="
git status --short --untracked-files=all | head -100
cd /root/milk-shop
cat > .gitignore <<'EOF'
node_modules/
.next/
out/
coverage/
.env
.env.*
!.env.example
*.log
*.pem
*.key
*.bak
*.backup
*.before*
*.error-backup
*.realtime-backup
*.status-backup
*schema_backup*
.DS_Store
EOF

echo "===== PASSWORD SCRIPT CHECK ====="
cat frontend/scripts/reset-admin-password.mjs
echo "===== SUPABASE CONFIG CHECK ====="
sed -n '1,100p' frontend/src/lib/supabase.ts
echo "===== UPDATED GIT STATUS ====="
git status --short
cd /root/milk-shop
echo "===== PASSWORD RESET SCRIPT ====="
sed -n '1,160p' frontend/scripts/reset-admin-password.mjs
echo "===== SECRET PATTERN SCAN ====="
grep -RInE "service_role|SUPABASE_SERVICE_ROLE_KEY|sb_secret_|eyJ[A-Za-z0-9_-]{20,}|password[[:space:]]*[:=]"   README.md demo frontend/src frontend/scripts supabase   --exclude-dir=node_modules --exclude='*.bak' --exclude='*.backup' 2>/dev/null | head -60
echo "===== IGNORED ENV CHECK ====="
git check-ignore frontend/.env.local
cd /root/milk-shop
git add .
echo "===== STAGED FILES ====="
git diff --cached --name-only
echo "===== CHECK FOR ACCIDENTAL SECRETS ====="
git diff --cached --check
git status --short
cd /root/milk-shop
git diff --cached --name-only   | grep -Ei '(backup|before|\.bak$|\.log$)'   | while IFS= read -r file; do       git restore --staged -- "$file";     done
echo "===== BACKUP FILES CHECK ====="
git diff --cached --name-only | grep -Ei '(backup|before|\.bak$|\.log$)' || echo "No backup files staged"
echo "===== FINAL STAGED FILE COUNT ====="
git diff --cached --name-only | wc -l
echo "===== STATUS ====="
git status --short
cd /root/milk-shop
git diff --cached --check
git status --short
git commit -m "Update Smart Milk Shop application"
git push origin main
cd /root/milk-shop/frontend
echo "===== SCHEDULE BUTTON ====="
grep -n -B 8 -A 25 "Schedule" src/app/customer/page.tsx
echo "===== CALENDAR CONDITIONS ====="
grep -n "showCalendar\|setShowCalendar\|showOrderHistory\|checkoutStep" src/app/customer/page.tsx
cd /root/milk-shop/frontend
sed -n '600,910p' src/app/customer/page.tsx
cd /root/milk-shop/frontend
sed -n '875,1045p' src/app/customer/page.tsx
cd /root/milk-shop/frontend
cp src/app/customer/page.tsx /tmp/customer-before-schedule-fix.tsx
python3 - <<'PY'
from pathlib import Path

p = Path("src/app/customer/page.tsx")
s = p.read_text()

start = s.find("        {showCalendar && (")
end_marker = "        )}\n      </header>"

if start == -1:
    raise SystemExit("Schedule panel start not found. No changes made.")

end = s.find(end_marker, start)
if end == -1:
    raise SystemExit("Schedule panel end not found. No changes made.")

panel_end = end + len("        )}")
panel = s[start:panel_end]

s = s[:start] + s[panel_end:]
header_end = "      </header>"
pos = s.find(header_end, start)

if pos == -1:
    raise SystemExit("Header closing tag not found. No changes made.")

pos += len(header_end)
s = s[:pos] + "\n\n      " + panel.strip() + s[pos:]

p.write_text(s)
print("Schedule panel moved outside sticky header.")
PY

npm run build
cd /root/milk-shop/frontend
PID=$(sudo ss -ltnp | grep ':3000' | grep -oP 'pid=\K[0-9]+' | head -1)
if [ -n "$PID" ]; then sudo kill "$PID"; fi
nohup npm run start -- --hostname 0.0.0.0 > next.log 2>&1 &
sleep 4
tail -15 next.log
cd /root/milk-shop/frontend
PID=$(sudo ss -ltnp | grep ':3000' | grep -oP 'pid=\K[0-9]+' | head -1)
if [ -n "$PID" ]; then sudo kill "$PID"; fi
nohup npm run start -- --hostname 0.0.0.0 > next.log 2>&1 &
sleep 4
tail -15 next.log
cd /root/milk-shop/frontend
echo "===== PORT 3000 ====="
sudo ss -ltnp | grep ':3000' || true
echo "===== NEXT.JS LOG ====="
tail -60 next.log
echo "===== BUILD CHECK ====="
ls -ld .next 2>/dev/null || true
echo "===== RUNNING NODE ====="
ps aux | grep '[n]ext'
cd /root/milk-shop/frontend
echo "===== LOCAL WEBSITE RESPONSE ====="
curl -I --max-time 10 http://127.0.0.1:3000/customer
echo "===== CUSTOMER PAGE RESPONSE ====="
curl -s --max-time 10 http://127.0.0.1:3000/customer | head -c 1000
echo
echo "===== LATEST LOG ====="
tail -30 next.log
cd /root/milk-shop/frontend
curl -s -o /dev/null -w "CSS: %{http_code}\n" http://127.0.0.1:3000/_next/static/chunks/2g0llgze-sj8m.css
curl -s -o /dev/null -w "JS: %{http_code}\n" http://127.0.0.1:3000/_next/static/chunks/3b3-i7u7clpyy.js
echo "===== PUBLIC IP ====="
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4
echo
echo "===== FIREWALL ====="
sudo systemctl status firewalld --no-pager
sudo iptables -L INPUT -n -v
Test-NetConnection 54.224.165.98 -Port 3000
echo "===== NETWORK INTERFACE ====="
ip route
echo "===== PORT 3000 LISTENER ====="
sudo ss -ltnp | grep ':3000'
echo "===== EC2 SECURITY GROUP METADATA ====="
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
MAC=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/mac)
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/network/interfaces/macs/$MAC/security-group-ids
ll
cd /var/
ll
cd log
ll
cd
uname
uname -r
uname -a
clear
uptime
uptime -p
hostename
hostname
hostname -i
hostnamectl set-hostname "Ashok"
hostname
ip addr
ip adr
ip route
ifconfig
date
datectl
timedatectl
timedatectl set-timezone Asia/Kolkata
date
who
whoami
ps
ps -ef
clear
ll
ll -a
ll -r
cd milk-shop/
ll -r
ll -t
cd
vi ashok
cat ashok 
cat>>ashok hello
cat>ashok hello
cat>ashok : hello
cat>>ashok hello 
cat>>ashok 
cat ashok 
cat>ashok 
cat ashok 
nslookup Ashok
ip addr
ll
cat>ashok 
cat ashok 
sed -i 's/[[:space:]]\+[^[:space:]]\+$//' filename.txt
sed -i 's/[[:space:]]\+[^[:space:]]\+$//' ashok 
cat ashok 
mkdir a1..a4
ll
rm -rf a1..a4/
mkdir a1
cp ashok a1/
ll
cd a1/
ll
cd
cd a1/
rm -rf ashok 
cd
mv ashok a1/
ll
cd a1/
ll
useradd sai
passwd sai
userdel sai 
cat /etc/passwd
clear
chown username a1/
cd a1/
mv ashok /
ll
cd
ll
cd /
ll
mv ashok ~
cd
ll
chown username ashok 
useradd sai
chown username ashok 
chown ashok file.txt
useradd nelluri
chown nelluri ashok 
ll
chown user:group nelluri
chown nelluri:group ashok 
ll
clear
ll
chmod ashok 244
ll
chmod 244 ashok 
ll
chmod 777 ashok
ll
c;lear
clear
lscpu
lsblk -a
free
clear
free
free -m
df
df -h
cd /tmp/
ll
du -sh
df -h
cd
df -h
cat /proc/cpuinfo 
ls -lrt
head ashok 
tail ashok 
wc ashok 
find . -f -prem 777
find . f -prem 777
find . f -perm 777
find . -type f -perm 777
ll
ps
systemctl 
clear
