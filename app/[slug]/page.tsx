import Site from '../site';
import { notFound } from 'next/navigation';
export default async function Page({params}:{params:Promise<{slug:string}>}){const {slug}=await params; if(!['faq','services','repairs','repair-story','racket-lab','diagnostic','how-it-works','second-life','clubs','about','booking','whatsapp','privacy','terms'].includes(slug))notFound();return <Site page={slug}/>}
