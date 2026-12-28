'use server'

import { createClient } from '@/lib/supabase/server'

/**
 * Génère le prochain numéro de facture ou avoir de manière centralisée côté serveur.
 * Format : `FAC-YYYY-NNNNN` ou `AV-YYYY-NNNNN`.
 *
 * Conformité facturation FR : le numéro est attribué à l'émission et la séquence
 * est calculée à partir des factures existantes de l'année en cours (pas de numéro
 * inventé côté client). Sous forte concurrence, verrouiller au niveau BDD serait le
 * prochain pas (table de compteurs dédiée).
 */
export async function generateInvoiceNumber(input: {
  businessId: string
  type: 'invoice' | 'credit_note'
}): Promise<string> {
  const { businessId, type } = input
  const supabase = await createClient()
  const year = new Date().getFullYear()
  const prefix = type === 'credit_note' ? 'AV' : 'FAC'

  const { data: last } = await supabase
    .from('invoices')
    .select('number')
    .eq('business_id', businessId)
    .ilike('number', `${prefix}-${year}-%`)
    .order('number', { ascending: false })
    .limit(1)
    .maybeSingle()

  let next = 1
  if (last?.number) {
    const match = String(last.number).match(/-(\d{5})$/)
    if (match) next = parseInt(match[1], 10) + 1
  }

  return `${prefix}-${year}-${String(next).padStart(5, '0')}`
}
