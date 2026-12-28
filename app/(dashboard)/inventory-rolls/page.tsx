import { createClient } from '@/lib/supabase/server'
import { redirect } from 'next/navigation'
import { RollsClient } from './rolls-client'
import { getAuthUser } from '@/lib/auth-user'
import { getBusinessForUser } from '@/lib/business'

export default async function InventoryRollsPage() {
  const user = await getAuthUser()
  if (!user) redirect('/login')

  // Check business access (owner OR employee)
  const business = await getBusinessForUser(user.id)
  if (!business) redirect('/onboarding')

  const supabase = await createClient()
  const { data: rolls } = await supabase.from('inventory_rolls').select('*').eq('business_id', business.id).order('created_at', { ascending: false })

  return <RollsClient initialRolls={rolls || []} businessId={business.id} />
}
