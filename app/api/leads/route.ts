import {createClient} from '@supabase/supabase-js';
import {enquiryValidation,enquiryWhatsAppUrl} from '@/lib/whatsapp';
export async function POST(request:Request){
 const url=process.env.NEXT_PUBLIC_SUPABASE_URL,key=process.env.SUPABASE_SERVICE_ROLE_KEY;
 if(!url||!key)return Response.json({error:'Website enquiry storage is not configured. Please continue via WhatsApp.'},{status:503});
 const db=createClient(url,key,{auth:{persistSession:false,autoRefreshToken:false}});const written:string[]=[];
 try{
 const f=await request.formData(),raw=f.get('data');if(typeof raw!=='string'||raw.length>15000)return Response.json({error:'Invalid enquiry'},{status:400});
 const data=JSON.parse(raw),invalid=enquiryValidation(data,data.kind==='booking');if(invalid)return Response.json({error:invalid.message},{status:400});
 const photos=f.getAll('photos').filter((x):x is File=>typeof x!=='string');if(photos.length>3||photos.some(p=>p.size>5000000||!['image/jpeg','image/png','image/webp'].includes(p.type)))return Response.json({error:'Use up to three JPG, PNG or WebP images, 5 MB each.'},{status:400});
 const id='RM-'+new Date().getFullYear()+'-'+crypto.randomUUID().slice(0,8).toUpperCase();
 for(const [n,p] of photos.entries()){const path=id+'/'+n;const r=await db.storage.from('enquiry-photos').upload(path,p,{contentType:p.type});if(r.error)throw r.error;written.push(path);}
 const r=await db.from('enquiries').insert({id,data:{...data,photos:written}});if(r.error)throw r.error;
 return Response.json({id,url:enquiryWhatsAppUrl(data,photos.map(p=>p.name))});
 }catch{if(written.length)await db.storage.from('enquiry-photos').remove(written);return Response.json({error:'Could not save a website copy. Continue via WhatsApp.'},{status:503});}
}
