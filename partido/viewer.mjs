import RFB from './core/rfb.js';
const $=id=>document.getElementById(id);
const map={Up:[0xff52,'ArrowUp'],Down:[0xff54,'ArrowDown'],Left:[0xff51,'ArrowLeft'],Right:[0xff53,'ArrowRight'],Return:[0xff0d,'Enter'],Escape:[0xff1b,'Escape']};
for(const k of 'wasdqzec')map[k]=[k.charCodeAt(0),'Key'+k.toUpperCase()];
let rfb=null,connected=false;
const pressed=new Map();
function releaseAll(){for(const key of new Set(pressed.values())){const [sym,code]=map[key];if(connected)rfb.sendKey(sym,code,false)}pressed.clear()}
function release(id){const key=pressed.get(id);if(!key)return;pressed.delete(id);if(![...pressed.values()].includes(key)&&connected){const [sym,code]=map[key];rfb.sendKey(sym,code,false)}}
function disconnect(){releaseAll();if(rfb){rfb.disconnect();rfb=null;}connected=false;$('connect').hidden=false;$('status').textContent='Desconectado'}
$('connect').addEventListener('submit',e=>{e.preventDefault();disconnect();const password=$('password').value;$('password').value='';const url=new URL('../websockify',location.href);url.protocol=location.protocol==='https:'?'wss:':'ws:';const client=new RFB($('screen'),url.href,{credentials:{password}});rfb=client;client.scaleViewport=true;client.resizeSession=false;client.addEventListener('connect',()=>{if(rfb!==client)return;connected=true;$('status').textContent='Conectado';$('connect').hidden=true});client.addEventListener('disconnect',()=>{if(rfb!==client)return;connected=false;pressed.clear();rfb=null;$('status').textContent='Conexión cerrada';$('connect').hidden=false});client.addEventListener('securityfailure',()=>{$('status').textContent='Clave incorrecta'});$('status').textContent='Conectando…'});
$('disconnect').addEventListener('click',disconnect);
for(const b of document.querySelectorAll('button[data-key]')){const key=b.dataset.key;b.addEventListener('pointerdown',e=>{e.preventDefault();if(!connected)return;b.setPointerCapture(e.pointerId);if(![...pressed.values()].includes(key)){const [sym,code]=map[key];rfb.sendKey(sym,code,true)}pressed.set(e.pointerId,key)});for(const type of ['pointerup','pointercancel','lostpointercapture'])b.addEventListener(type,e=>release(e.pointerId));b.addEventListener('contextmenu',e=>e.preventDefault())}
window.addEventListener('blur',releaseAll);document.addEventListener('visibilitychange',()=>{if(document.hidden)releaseAll()});window.addEventListener('pagehide',disconnect);
