import { cert, getApps, initializeApp } from 'npm:firebase-admin@14.5.0/app';
import { getAuth } from 'npm:firebase-admin@14.5.0/auth';
const credentials = JSON.parse(Deno.env.get('FIREBASE_SERVICE_ACCOUNT_JSON') ?? '{}');
if (credentials.project_id !== 'modern-digital-library') throw new Error('Wrong server configuration');
const app = getApps()[0] ?? initializeApp({credential:cert(credentials),projectId:credentials.project_id});
export async function verifiedSession(request: Request): Promise<string> {
 const header=request.headers.get('authorization');
 if(!header?.startsWith('Bearer ')||header.length>16000)throw new Error('Session required');
 const token=header.slice(7);const auth=getAuth(app);const claims=await auth.verifyIdToken(token,true);
 const user=await auth.getUser(claims.uid);
 if(user.disabled||!user.emailVerified)throw new Error('Verified account required');
 return token;
}
export async function userRpc(token:string,name:string,params:Record<string,unknown>={}) {
 const response=await fetch('https://wifoldjrgtltiibdsasr.supabase.co/rest/v1/rpc/'+name,{
  method:'POST',headers:{apikey:Deno.env.get('SUPABASE_ANON_KEY')!,authorization:'Bearer '+token,'content-type':'application/json'},body:JSON.stringify(params),signal:AbortSignal.timeout(15000),
 });
 if(!response.ok)throw new Error(response.status===429?'Rate limited':'Database request denied');
 return response.json();
}
export const json=(status:number,value:unknown)=>new Response(JSON.stringify(value),{status,headers:{'content-type':'application/json','cache-control':'no-store'}});
