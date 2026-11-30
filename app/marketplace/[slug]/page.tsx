import Site from '../../site';
import {createClient} from '@supabase/supabase-js';
export async function generateMetadata({params}:{params:Promise<{slug:string}>}){
 const {slug}=await params,url=process.env.NEXT_PUBLIC_SUPABASE_URL,key=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
 if(!url||!key)return {title:'Racket | RACKETMAN'};
 const db=createClient(url,key,{auth:{persistSession:false,autoRefreshToken:false}});
 const {data}=await db.from('products').select('name,seo_title,meta_description,description').eq('slug',slug).eq('status','published').maybeSingle();
 return data?{title:data.seo_title||data.name+' | RACKETMAN',description:data.meta_description||data.description?.slice(0,160)}:{title:'Racket unavailable | RACKETMAN',robots:{index:false}};
}
export default async function Page({params}:{params:Promise<{slug:string}>}){const {slug}=await params;return <Site page="marketplace" productSlug={slug}/>}
