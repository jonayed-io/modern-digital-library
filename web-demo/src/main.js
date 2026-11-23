import './style.css';
import {gsap} from 'gsap';
const base='https://wifoldjrgtltiibdsasr.supabase.co';
// Public client key; all personal data requires a separately verified Firebase JWT.
const publicKey='sb_publishable_goTnw78esHTQBU12wDoi0w_YvaO34gp';
let session=null;
const app=document.querySelector('#app');
app.innerHTML=`<div class="p-5 max-w-xl mx-auto"><header class="rounded-3xl bg-[#173f35] text-white p-7 mb-6"><p class="text-xs tracking-widest text-amber-200 mb-4">MODERN DIGITAL LIBRARY</p><h1 class="text-3xl font-bold leading-tight">আপনার পড়ার<br>একটি ছোট্ট পৃথিবী।</h1><p class="mt-4 text-sm opacity-80">নিজের অগ্রগতি, এক জায়গায়।</p></header><div id="status" role="status" class="text-sm mb-4">অ্যাকাউন্টের সঙ্গে সংযোগ হচ্ছে…</div><section id="stats" class="grid grid-cols-2 gap-3"></section><section class="mt-5 rounded-3xl bg-white p-5"><h2 class="font-bold text-lg mb-4">লাইব্রেরির বিষয়গুলো</h2><div id="categories"></div></section><button id="refresh" class="w-full rounded-2xl bg-[#173f35] text-white font-bold py-4 mt-5 disabled:opacity-50" disabled>তথ্য আপডেট করুন</button><p class="text-xs text-center mt-4 opacity-60">আপনার পড়ার পরিকল্পনা শুধু আপনিই দেখতে পান।</p></div>`;
const status=document.querySelector('#status'),button=document.querySelector('#refresh');
const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches;
function animate(target,vars){if(!reduced)gsap.from(target,{duration:.65,stagger:.08,...vars});}
async function refresh(){
 if(!session)return;button.disabled=true;status.textContent='তথ্য আনা হচ্ছে…';
 try{
 const r=await fetch(`${base}/rest/v1/rpc/library_reading_summary`,{method:'POST',headers:{apikey:publicKey,Authorization:`Bearer ${session}`,'Content-Type':'application/json'},body:'{}'});
 if(!r.ok)throw Error();const data=await r.json();
 const labels={books:'লাইব্রেরির বই',my_uploads:'আপনার যোগ করা',planned:'পড়ার পরিকল্পনা',completed:'পড়া শেষ',comments:'আপনার আলোচনা',ratings:'আপনার রেটিং'};
 const stats=document.querySelector('#stats');stats.replaceChildren();
 for(const [key,label] of Object.entries(labels)){
  const card=document.createElement('article');card.className='stat rounded-2xl bg-white p-5';
  const value=document.createElement('p');value.className='text-3xl font-bold mb-2';value.textContent=String(data[key]??0);
  const name=document.createElement('p');name.className='text-xs opacity-70';name.textContent=label;card.append(value,name);stats.append(card);
 }
 const cats=document.querySelector('#categories');cats.replaceChildren();
 for(const row of data.categories??[]){
  const box=document.createElement('div');box.className='mb-4';
  const label=document.createElement('p');label.className='text-sm mb-2';label.textContent=`${row.category}: ${row.count}`;
  const track=document.createElement('div');track.className='h-2 rounded-full bg-stone-100 overflow-hidden';
  const bar=document.createElement('div');bar.className='bar h-full rounded-full bg-[#c28b40]';bar.style.width=`${Math.max(0,Math.min(100,100*Number(row.count)/Math.max(1,Number(data.books))))}%`;track.append(bar);box.append(label,track);cats.append(box);
 }
 status.textContent='আপনার অ্যাকাউন্টের বর্তমান তথ্য';animate('.stat',{y:20,opacity:0});animate('.bar',{scaleX:0,transformOrigin:'left'});
 }catch{status.textContent='সংযোগ পাওয়া যায়নি। আবার চেষ্টা করুন।';}finally{button.disabled=false;}
}
window.setLibrarySession=token=>{if(typeof token==='string'&&token.length<16384){session=token;refresh();}};
button.addEventListener('click',refresh);animate('header',{y:16,opacity:0});
