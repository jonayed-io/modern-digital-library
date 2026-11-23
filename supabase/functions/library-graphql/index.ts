import {buildSchema,graphql,parse,visit} from 'npm:graphql@16.11.0';
import {verifiedSession,userRpc,json} from '../_shared/firebase-session.ts';
const schema=buildSchema(`
 type Book { id: ID!, title: String!, author: String!, category: String!, description: String!, likes: Int!, dislikes: Int! }
 type BookPage { items: [Book!]!, total: Int!, page: Int!, page_size: Int! }
 type ReadingSummary { username: String, books: Int!, my_uploads: Int!, comments: Int!, ratings: Int!, planned: Int!, completed: Int! }
 type Query { books(page: Int = 0, category: String, search: String = ""): BookPage!, readingSummary: ReadingSummary! }
`);
Deno.serve(async request=>{
 if(request.method!=='POST')return json(405,{errors:[{message:'POST required'}]});
 let token:string;try{token=await verifiedSession(request)}catch{return json(401,{errors:[{message:'Verified session required'}]})}
 try {
  const text=await request.text();if(text.length>10000)return json(413,{errors:[{message:'Query too large'}]});
  const body=JSON.parse(text);if(typeof body.query!=='string'||body.query.length>4096)throw Error('Invalid query');
  const ast=parse(body.query);let fields=0;let forbidden=false;
  visit(ast,{Field(){fields++},FragmentSpread(){forbidden=true}});
  if(fields>40||forbidden)return json(400,{errors:[{message:'Query complexity limit exceeded'}]});
  const result=await graphql({schema,source:body.query,variableValues:body.variables,rootValue:{
   books:({page=0,category=null,search=''})=>userRpc(token,'library_list_books',{p_page:page,p_category:category,p_search:search}),
   readingSummary:()=>userRpc(token,'library_reading_summary'),
  }});
  return json(200,{...result,errors:result.errors?.map(e=>({message:e.originalError?'Query could not be completed':e.message}))});
 }catch{return json(400,{errors:[{message:'Invalid GraphQL query'}]})}
});
