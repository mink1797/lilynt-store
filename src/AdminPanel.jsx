import React, { useEffect, useState } from "react";
import { supabase } from "./lib/supabase";
import "./AdminPanel.css";

const empty = { name:"", slug:"", audience:"women", product_type:"ethnic-wear", price:"", compare:"", image:"", description:"", sizes:"S,M,L,XL", stock:"5", featured:false };

export default function AdminPanel(){
  const [session,setSession]=useState(null);
  const [authorized,setAuthorized]=useState(false);
  const [checking,setChecking]=useState(true);
  const [email,setEmail]=useState("");
  const [notice,setNotice]=useState("");
  const [busy,setBusy]=useState(false);
  const [products,setProducts]=useState([]);
  const [form,setForm]=useState(empty);

  async function check(user){
    if(!user){setAuthorized(false);setChecking(false);return;}
    const {data,error}=await supabase.from("store_user_roles").select("role").eq("user_id",user.id);
    setAuthorized(!error && (data||[]).some(x=>["admin","catalog_manager"].includes(x.role)));
    setChecking(false);
  }
  useEffect(()=>{
    if(!supabase){setChecking(false);return;}
    supabase.auth.getSession().then(({data})=>{setSession(data.session);check(data.session?.user)});
    const {data:{subscription}}=supabase.auth.onAuthStateChange((_event,next)=>{setSession(next);check(next?.user)});
    return ()=>subscription.unsubscribe();
  },[]);
  async function load(){
    if(!supabase||!authorized)return;
    const {data,error}=await supabase.from("store_products").select("id,name,slug,audience,price_paise,status,created_at").order("created_at",{ascending:false}).limit(100);
    if(error){setNotice(error.message);return;}setProducts(data||[]);
  }
  useEffect(()=>{load()},[authorized]);
  async function signIn(e){
    e.preventDefault();setBusy(true);setNotice("");
    const {error}=await supabase.auth.signInWithOtp({email,options:{emailRedirectTo:window.location.origin+"/admin"}});
    setNotice(error?error.message:"A secure sign-in link has been sent if this email is registered and allowed.");
    setBusy(false);
  }
  async function createProduct(e){
    e.preventDefault();setBusy(true);setNotice("");
    const price=Math.round(Number(form.price)*100), compare=form.compare?Math.round(Number(form.compare)*100):null;
    if(!Number.isFinite(price)||price<=0||compare!==null&&compare<price){setNotice("Enter a valid selling price and a compare-at price greater than or equal to it.");setBusy(false);return;}
    const slug=form.slug.trim()||form.name.toLowerCase().trim().replace(/[^a-z0-9]+/g,"-").replace(/^-|-$/g,"");
    const {data:product,error}=await supabase.from("store_products").insert({name:form.name.trim(),slug,audience:form.audience,product_type:form.product_type,price_paise:price,compare_at_price_paise:compare,description:form.description.trim(),featured:form.featured,status:"draft"}).select().single();
    if(error){setNotice(error.message);setBusy(false);return;}
    const sizes=form.sizes.split(",").map(x=>x.trim()).filter(Boolean);
    const stock=Math.max(0,Math.floor(Number(form.stock)||0));
    const variants=sizes.map(size=>({product_id:product.id,size,stock_quantity:stock,is_active:true}));
    if(variants.length){const {error:variantError}=await supabase.from("store_variants").insert(variants);if(variantError)setNotice("Product saved, but variants need attention: "+variantError.message);}
    if(form.image.trim()){const {error:mediaError}=await supabase.from("store_product_media").insert({product_id:product.id,url:form.image.trim(),alt_text:form.name.trim(),sort_order:0});if(mediaError)setNotice("Product saved, but image could not be added: "+mediaError.message);}
    if(!notice)setNotice("Product saved as draft. Review its details and publish only after confirming stock, images and pricing.");
    setForm(empty);await load();setBusy(false);
  }
  async function publish(id,status){const next=status==="active"?"draft":"active";const {error}=await supabase.from("store_products").update({status:next}).eq("id",id);setNotice(error?error.message:"Product status updated.");await load();}
  async function signOut(){await supabase.auth.signOut();setAuthorized(false);setSession(null);}
  if(!supabase)return <main className="admin-shell"><h1>LILYNT Admin</h1><p>Supabase preview configuration is missing.</p></main>;
  return <main className="admin-shell">
    <header className="admin-header"><a href="/" className="admin-brand">LILYNT <span>STORE ADMIN</span></a><a href="/">VIEW STORE ↗</a></header>
    <section className="admin-panel">
      <div className="admin-eyebrow">LILYNT COMMERCE MANAGEMENT</div>
      <h1>Store administration</h1>
      {notice&&<div className="admin-notice" role="status">{notice}</div>}
      {checking?<p>Checking secure access…</p>:!session?<form className="admin-login" onSubmit={signIn}><p>Sign in using your authorised LILYNT team email. We will send a secure sign-in link.</p><label>Email address<input type="email" required value={email} onChange={e=>setEmail(e.target.value)} placeholder="you@lilynt.com"/></label><button disabled={busy}>{busy?"SENDING…":"SEND SECURE SIGN-IN LINK"}</button></form>:!authorized?<div className="admin-denied"><h2>Access not assigned</h2><p>This account is signed in but does not have a LILYNT catalogue-management role. Ask an existing administrator to assign <code>catalog_manager</code> or <code>admin</code>.</p><button onClick={signOut}>SIGN OUT</button></div>:<>
        <div className="admin-toolbar"><div><h2>Products</h2><p>Create products as drafts, then publish after checking every detail.</p></div><button onClick={signOut}>SIGN OUT</button></div>
        <div className="admin-grid">
          <form className="admin-product-form" onSubmit={createProduct}>
            <h3>Add a product</h3>
            <label>Product name<input required value={form.name} onChange={e=>setForm({...form,name:e.target.value})}/></label>
            <label>URL slug<input value={form.slug} onChange={e=>setForm({...form,slug:e.target.value})} placeholder="auto-generated if blank"/></label>
            <div className="admin-two"><label>Audience<select value={form.audience} onChange={e=>setForm({...form,audience:e.target.value})}><option value="women">Women</option><option value="girls">Girls</option><option value="kids">Kids</option></select></label><label>Style<select value={form.product_type} onChange={e=>setForm({...form,product_type:e.target.value})}><option value="ethnic-wear">Ethnic wear</option><option value="western-wear">Western wear</option><option value="everyday-wear">Everyday wear</option></select></label></div>
            <div className="admin-two"><label>Price (₹)<input type="number" min="1" step="0.01" required value={form.price} onChange={e=>setForm({...form,price:e.target.value})}/></label><label>MRP (₹)<input type="number" min="1" step="0.01" value={form.compare} onChange={e=>setForm({...form,compare:e.target.value})}/></label></div>
            <label>Image URL<input type="url" value={form.image} onChange={e=>setForm({...form,image:e.target.value})} placeholder="https://…"/></label>
            <label>Description<textarea rows="3" value={form.description} onChange={e=>setForm({...form,description:e.target.value})}/></label>
            <label>Sizes (comma separated)<input value={form.sizes} onChange={e=>setForm({...form,sizes:e.target.value})}/></label>
            <label>Initial stock per size<input type="number" min="0" step="1" value={form.stock} onChange={e=>setForm({...form,stock:e.target.value})}/></label>
            <label className="admin-check"><input type="checkbox" checked={form.featured} onChange={e=>setForm({...form,featured:e.target.checked})}/> Feature on homepage</label>
            <button disabled={busy}>{busy?"SAVING…":"SAVE PRODUCT AS DRAFT"}</button>
          </form>
          <section className="admin-products"><h3>Catalogue ({products.length})</h3>{products.length===0?<p>No products yet. Add your first item.</p>:products.map(p=><article key={p.id}><div><b>{p.name}</b><small>{p.audience} · ₹{(p.price_paise/100).toLocaleString("en-IN")} · {p.status}</small></div><button onClick={()=>publish(p.id,p.status)}>{p.status==="active"?"UNPUBLISH":"PUBLISH"}</button></article>)}</section>
        </div>
      </>}
    </section>
  </main>;
}
