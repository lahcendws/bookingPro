import { NextRequest, NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'
import { MODULES, ModuleKey } from '@/lib/modules'
import { getAuthUser } from '@/lib/auth-user'
import { getBusinessForUser } from '@/lib/business'

const VALID_MODULES = Object.keys(MODULES) as ModuleKey[]

export async function PATCH(req: NextRequest) {
  const supabase = await createClient()
  const user = await getAuthUser()
  if (!user) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })

  // Seuls les propriétaires peuvent modifier les modules activés
  const business = await getBusinessForUser(user.id)
  if (!business || !('isOwner' in business && business.isOwner === true)) {
    return NextResponse.json({ error: 'Forbidden' }, { status: 403 })
  }

  const body = await req.json() as { enabled_modules?: unknown }

  if (!Array.isArray(body.enabled_modules)) {
    return NextResponse.json({ error: 'enabled_modules must be an array' }, { status: 400 })
  }

  const modules = (body.enabled_modules as unknown[]).filter(
    (m): m is string => typeof m === 'string' && (VALID_MODULES as string[]).includes(m)
  )

  const { error } = await supabase
    .from('businesses')
    .update({ enabled_modules: modules })
    .eq('id', business.id)

  if (error) return NextResponse.json({ error: error.message }, { status: 500 })

  return NextResponse.json({ ok: true })
}
