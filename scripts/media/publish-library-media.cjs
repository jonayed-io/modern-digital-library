// Upload only original public learning assets; server credentials stay on stdin.
const fs=require('node:fs'),path=require('node:path'),{execFileSync}=require('node:child_process');
const root=path.resolve(__dirname,'../..'),base='https://wifoldjrgtltiibdsasr.supabase.co';
const entries=JSON.parse(fs.readFileSync(path.join(root,'output/media/manifest.json')));
const keys=JSON.parse(fs.readFileSync(path.join(root,'.local/secrets/supabase-otp-test-keys.json'))).keys;
const key=keys.find(k=>k.name==='service_role')?.api_key??keys.find(k=>k.type==='secret')?.api_key;
if(!key)throw Error('Server credential unavailable');
const bucket='library-learning-media';
function request(route,method,body,file,mime){
 const lines=['url = '+JSON.stringify(base+route),'request = '+JSON.stringify(method),...['apikey: '+key,'authorization: Bearer '+key,'content-type: '+(mime??'application/json')].map(v=>'header = '+JSON.stringify(v))];
 if(file){lines.push('header = "x-upsert: true"');lines.push('data-binary = '+JSON.stringify('@'+file));}
 else if(body!==undefined)lines.push('data = '+JSON.stringify(JSON.stringify(body)));
 const raw=execFileSync('curl',['-4','--silent','--show-error','--connect-timeout','10','--max-time','90','--write-out','\n%{http_code}','--config','-'],{input:lines.join('\n'),maxBuffer:1048576}).toString();
 const last=raw.lastIndexOf('\n'),status=Number(raw.slice(last+1));return {status,text:raw.slice(0,last)};
}
const got=request('/storage/v1/bucket/'+bucket,'GET');
const bucketInfo=JSON.parse(got.text);
console.log('Bucket lookup status:',got.status,'storage status:',bucketInfo.statusCode??'ok','error:',bucketInfo.error??'none');
if(got.status===404||String(bucketInfo.statusCode)==='404'){const made=request('/storage/v1/bucket','POST',{id:bucket,name:bucket,public:true,file_size_limit:15728640,allowed_mime_types:['video/mp4','audio/mpeg']});if(made.status>=300)throw Error('Bucket creation HTTP '+made.status);}
else if(got.status!==200||JSON.parse(got.text).public!==true)throw Error('Unexpected bucket configuration');
for(const e of entries){const file=path.join(root,'output/media',e.file);if(fs.statSync(file).size>15728640)throw Error('Asset too large');const r=request('/storage/v1/object/'+bucket+'/v1/'+e.file,'POST',undefined,file,e.kind==='video'?'video/mp4':'audio/mpeg');if(r.status>=300)throw Error('Upload HTTP '+r.status);console.log('Uploaded original '+e.kind+': '+e.file);}
const quote=s=>"'"+s.replaceAll("'","''")+"'";
const old={0:'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',3:'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'};
let sql='-- Original Bengali library lessons; preserves user-added media and existing IDs.\nbegin;\n';
entries.forEach((e,i)=>{const url=base+'/storage/v1/object/public/'+bucket+'/v1/'+e.file,id='a0560000-2026-4000-8000-'+String(i+1).padStart(12,'0');
 if(old[i])sql+=`update public.library_media set title=${quote(e.title)},kind=${quote(e.kind)},source_url=${quote(url)},credit=${quote(e.credit)} where source_url=${quote(old[i])};\n`;
 sql+=`insert into public.library_media(id,title,kind,source_url,credit) select ${quote(id)}::uuid,${quote(e.title)},${quote(e.kind)},${quote(url)},${quote(e.credit)} where not exists(select 1 from public.library_media where source_url=${quote(url)}) on conflict(id) do update set title=excluded.title,kind=excluded.kind,source_url=excluded.source_url,credit=excluded.credit;\n`;
 e.source_url=url;
});sql+='commit;\n';
fs.writeFileSync(path.join(root,'supabase/migrations/202611250001_library_learning_media.sql'),sql);
fs.writeFileSync(path.join(root,'output/media/manifest.json'),JSON.stringify(entries,null,2));
console.log('Uploaded 6 original public assets; generated idempotent database migration (not applied by this script).');
