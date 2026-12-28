import { createClient } from '@/lib/supabase/server'
import { Header } from '@/components/layout/header'
import { redirect } from 'next/navigation'
import { InvoicesClient } from './invoices-client'
import { getAuthUser } from '@/lib/auth-user'
import { getBusinessForUser } from '@/lib/business'

// Called by Next.js App Router for route /invoices.
// Reads public.invoices, public.quotes, public.clients, public.invoice_lines, public.payments.

export default async function InvoicesPage() {
  const user = await getAuthUser()
  if (!user) redirect('/login')

  // Check business access (owner OR employee)
  const business = await getBusinessForUser(user.id)
  if (!business) redirect('/onboarding')

  const supabase = await createClient()

  const [{ data: invoices }, { data: quotes }, { data: clients }] = await Promise.all([
    supabase
      .from('invoices')
      .select('*, clients(name, phone), invoice_lines(*), payments(*)')
      .eq('business_id', business.id)
      .order('created_at', { ascending: false }),
    supabase
      .from('quotes')
      .select('*, clients(name, phone), quote_lines(*)')
      .eq('business_id', business.id)
      .order('created_at', { ascending: false }),
    supabase
      .from('clients')
      .select('id, name, phone')
      .eq('business_id', business.id)
      .order('name')
  ])

  return (
    <InvoicesClient
      initialInvoices={invoices || []}
      quotes={quotes || []}
      clients={clients || []}
      businessId={business.id}
    />
  )
}
