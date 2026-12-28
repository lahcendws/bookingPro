import { createClient } from '@/lib/supabase/server'
import { redirect } from 'next/navigation'
import { WarrantiesClient } from './warranties-client'
import { getAuthUser } from '@/lib/auth-user'
import { getBusinessForUser } from '@/lib/business'

export default async function WarrantiesPage() {
  const user = await getAuthUser()
  if (!user) redirect('/login')

  // Check business access (owner OR employee)
  const business = await getBusinessForUser(user.id)
  if (!business) redirect('/onboarding')

  const supabase = await createClient()
  const { data: warranties } = await supabase.from('warranties').select('*, clients(name), vehicles(brand, model, plate_number)').eq('business_id', business.id).order('created_at', { ascending: false })
  const { data: vehicles } = await supabase.from('vehicles').select('id, brand, model, plate_number').eq('business_id', business.id)
  const { data: clients } = await supabase.from('clients').select('id, name').eq('business_id', business.id)

  return <WarrantiesClient initialWarranties={warranties || []} vehicles={vehicles || []} clients={clients || []} businessId={business.id} />
}
