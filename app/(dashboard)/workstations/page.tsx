import { createClient } from '@/lib/supabase/server'
import { WorkstationsClient } from './workstations-client'
import { redirect } from 'next/navigation'
import { getAuthUser } from '@/lib/auth-user'
import { getBusinessForUser } from '@/lib/business'

export default async function WorkstationsPage() {
  const user = await getAuthUser()
  if (!user) redirect('/login')

  const business = await getBusinessForUser(user.id)
  if (!business) redirect('/onboarding')

  const supabase = await createClient()

  const { data: workstations } = await supabase
    .from('workstations')
    .select('*')
    .eq('business_id', business.id)
    .order('created_at', { ascending: false })

  return <WorkstationsClient initialWorkstations={workstations || []} />
}
