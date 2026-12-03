// Appearance preferences are separate from shared KPI and account data.
(function () {
 'use strict';
 const key='nextgen-seasonal-theme-v1';
 function readPreference(){try{const saved=localStorage.getItem(key);return ['auto','christmas','standard'].includes(saved)?saved:'auto';}catch{return 'auto';}}
 function resolvedTheme(mode,date=new Date()){return mode==='christmas'||(mode==='auto'&&new Intl.DateTimeFormat('en',{timeZone:'Africa/Accra',month:'numeric'}).format(date)==='12')?'christmas':'standard';}
 let preference=readPreference();
 function applyTheme(){document.body.dataset.seasonalTheme=resolvedTheme(preference);const greeting=document.getElementById('seasonalGreeting');if(greeting)greeting.hidden=document.body.dataset.seasonalTheme!=='christmas';}
 applyTheme();
 const screen=document.getElementById('screen');if(!screen)return;
 const toolbar=document.createElement('section');toolbar.className='seasonal-toolbar';toolbar.setAttribute('aria-label','Seasonal appearance');
 toolbar.innerHTML='<div class="christmas-decor" aria-hidden="true"><img src="/nextgen-christmas-garland.svg?v=decor-20261203" alt=""></div><div id="seasonalGreeting" class="seasonal-greeting"><img class="christmas-tree" src="/nextgen-christmas-tree.svg?v=decor-20261203" alt="" aria-hidden="true"><div><h2>Merry Christmas, NextGen</h2><p>Thank you for your commitment and teamwork this year.</p></div><span class="seasonal-ornaments" aria-hidden="true">✧ ✦ ✧</span></div><div class="seasonal-choice"><label for="nextgenThemeSelect">Appearance</label><select id="nextgenThemeSelect" class="select" title="Choose the appearance for this device"><option value="auto">Automatic</option><option value="christmas">Christmas</option><option value="standard">Standard</option></select></div>';
 screen.before(toolbar);
 const select=document.getElementById('nextgenThemeSelect');for(const option of select.options)option.selected=option.value===preference;
 select.addEventListener('change',()=>{if(!['auto','christmas','standard'].includes(select.value))return;preference=select.value;try{localStorage.setItem(key,preference);}catch{}applyTheme();});
 // Use today's season, independent of the reporting month selected in the dashboard.
 document.addEventListener('visibilitychange',applyTheme);setInterval(applyTheme,60000);applyTheme();
})();
