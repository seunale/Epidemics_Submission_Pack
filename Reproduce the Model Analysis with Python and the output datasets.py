#!/usr/bin/env python
# coding: utf-8

# In[4]:


# Selection of Main beta value and Model checks

from pathlib import Path
import re, json
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.patches import Patch

INPUT = Path(r"HCV_full_comparison.xlsx")
OUT = Path(r"HCV_full_comparison_model_checks Revised")
if not INPUT.exists():
    fallback = Path('/mnt/data/HCV_full_comparison_model_checks/HCV_full_comparison_renamed_expanded.csv')
    if fallback.exists():
        INPUT = fallback
        OUT = Path('/mnt/data/HCV_full_comparison_model_checks')
    else:
        raise FileNotFoundError(f"Input not found: {INPUT}")
OUT.mkdir(parents=True, exist_ok=True)
if INPUT.suffix.lower() in ('.xlsx', '.xls'):
    d = pd.read_excel(INPUT)
else:
    with INPUT.open('r', encoding='utf-8-sig') as f:
        first_line = f.readline()
    d = pd.read_csv(INPUT, skiprows=6 if first_line.startswith('"BehaviorSpace') else 0, low_memory=False)
annual_stems={
'annual-primary-infections-list':'prim-infe','annual-never-infected-person-years-list':'nev-infe',
'annual-primary-incidence-rate-list':'prim-inc-rt','annual-infectious-days-list':'infec-days',
'annual-source-transmissions-list':'sour-trans','annual-transmission-rate-list':'trans-rt',
'annual-infectious-person-years-outer-list':'infec-per-yrs-out','annual-infectious-person-years-inner-list':'infec-per-yrs-inn',
'annual-infectious-person-years-core-list':'infec-per-yrs-cor',
'annual-source-transmissions-outer-list':'sour-trans-out','annual-source-transmissions-inner-list':'sour-trans-inn',
'annual-source-transmissions-core-list':'sour-trans-cor',
'annual-transmission-rate-outer-list':'trans-rt-out','annual-transmission-rate-inner-list':'trans-rt-inn',
'annual-transmission-rate-core-list':'trans-rt-cor',
'annual-prevalence-count-list':'prev','annual-prevalence-rate':'prev-rate',
'annual-new-infections-list':'new-inf','annual-incidence-rate':'inc-rate',
'annual-new-infections-outer-rate-list':'new-infec-out-rt','annual-new-infections-inner-rate-list':'new-infec-inn-rt',
'annual-new-infections-core-rate-list':'new-infec-cor-rt',
'annual-sharing-acts-list':'sharing-acts','annual-susceptible-sharing-acts-list':'susc-shar-acts',
'annual-infected-source-exposures-list':'infect-source-expo',
'annual-infected-source-exposures-outer-rate-list':'inf-sour-expo-out-rt',
'annual-infected-source-exposures-inner-rate-list':'inf-sour-exp-inn-rt',
'annual-infected-source-exposures-core-rate-list':'inf-sour-expo-cor-rt',
'mean-secondary-infections-list':'mean-sec-infec',
'mean-secondary-infections-excluding-recent-list':'mean-sec-infec-excl-rec',
'annual-susceptible-person-years-list':'susc-pers',
'annual-seeded-source-infections-list':'seeded-sour-infec',
'annual-nonseeded-source-infections-list':'nonseeded-sour-infec',
'annual-component-count-list':'comp-count',
'annual-largest-component-size-list':'largest-comp-size',
'annual-pair-component-count-list':'pair-comp-count',
'annual-partnerships-formed-list':'partn-formed',
'annual-partnerships-dissolved-list':'partn-diss'}
rename={'[run number]':'run-number','[step]':'step','replicate-id.1':'replicate-id-reporter','run-seed.1':'run-seed-reporter'}
maprows=[]
for c in d.columns:
    m=re.fullmatch(r'item ([0-7]) (.+)',c)
    if m and m.group(2) in annual_stems:
        new=f'{annual_stems[m.group(2)]}-y{int(m.group(1))+1}'
        rename[c]=new
    maprows.append({'original_column':c,'renamed_column':rename.get(c,c)})
assert len(set(rename.values()))==len(rename)
d=d.rename(columns=rename)
d.to_csv(OUT/'HCV_full_comparison_renamed_expanded.csv',index=False)
pd.DataFrame(maprows).to_csv(OUT/'column_mapping.csv',index=False)
assert len(d)==12000
assert d.groupby(['model-version','homophily-level','beta']).size().eq(100).all()
assert d['step'].eq(2912).all()
assert d['initial-stagger?'].astype(str).str.lower().eq('true').all()
assert np.isclose(d['baseline-treatment'],.05).all() and np.isclose(d['new-treatment-level'],.10).all()
assert d['verify-partnership-accounting-error'].eq(0).all()
assert d['verify-maximum-link-accounting-error'].eq(0).all()
assert d['verify-infected-reception-partition-error'].eq(0).all()
assert d['verify-annual-reception-partition-error'].eq(0).all()
assert d['verify-treatment-schedule'].eq('[0.05 0.05 0.1 0.1 0.1 0.1 0.1 0.1]').all()
# Structural fractions are only meaningful for M2-M5.
linkcols=['proportion-oo-links','proportion-ii-links','proportion-cc-links','proportion-cross-links']
assert np.allclose(d.loc[d['model-version']!='M1',linkcols].sum(axis=1),1,atol=1e-8)
assert (d.loc[d['model-version']!='M1',['count-outer-agents','count-inner-agents','count-core-agents']].sum(axis=1)==1001).all()
# Annual rates are model-reported rates; cross-check against numerator / person-years.
for y in range(1,9):
    expected=100*d[f'prim-infe-y{y}']/d[f'nev-infe-y{y}'].replace(0,np.nan)
    if not np.allclose(expected,d[f'prim-inc-rt-y{y}'],rtol=1e-7,atol=1e-7,equal_nan=True):
        print('WARNING: primary rate mismatch year',y,'max',np.nanmax(np.abs(expected-d[f'prim-inc-rt-y{y}'])))
BETA=.10; YEARS=np.arange(2012,2020); YNUM=np.arange(1,9)
colors={'M1':'#333d49','M2':'#2878a9','M3':'#258e75','M4':'#e5822a','M5':'#8754ad'}
gcolors={'outer':'#2878a9','inner':'#e5822a','core':'#8754ad'}
# Shared manuscript style (regular weight throughout)
FONT_SIZE = 12
TITLE_SIZE = 13
AXIS_LABEL_SIZE = 13
TICK_LABEL_SIZE = 11
LEGEND_SIZE = 11
LINE_WIDTH = 2.0
MARKER_SIZE = 4.5
AXIS_WIDTH = 0.9
TICK_WIDTH = 0.8
TICK_LENGTH = 3.0
GRID_WIDTH = 0.6
DPI = 550
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':FONT_SIZE,
    'font.weight':'normal','axes.titleweight':'normal','axes.labelweight':'normal',
    'axes.titlesize':TITLE_SIZE,'axes.labelsize':AXIS_LABEL_SIZE,
    'xtick.labelsize':TICK_LABEL_SIZE,'ytick.labelsize':TICK_LABEL_SIZE,
    'legend.fontsize':LEGEND_SIZE,'axes.linewidth':AXIS_WIDTH,
    'xtick.major.width':TICK_WIDTH,'ytick.major.width':TICK_WIDTH,
    'xtick.major.size':TICK_LENGTH,'ytick.major.size':TICK_LENGTH,
    'lines.linewidth':LINE_WIDTH,'lines.markersize':MARKER_SIZE,
    'grid.linewidth':GRID_WIDTH,'savefig.dpi':DPI,'pdf.fonttype':42,
    'ps.fonttype':42,'axes.spines.top':False,'axes.spines.right':False,
    'savefig.facecolor':'white'})
def save(fig,name):
    fig.savefig(OUT/f'{name}.png',dpi=DPI,bbox_inches='tight')
    fig.savefig(OUT/f'{name}.pdf',bbox_inches='tight')
    plt.close(fig)
def select(m,h='none',b=BETA):return d[(d['model-version']==m)&(d['homophily-level']==h)&np.isclose(d.beta,b)]
def annual(z,stem,mult=1):return np.array([z[f'{stem}-y{y}'].mean()*mult for y in YNUM])
def format_year(ax):
    ax.set_xticks(YEARS);ax.set_xlim(2012,2019);ax.set_xlabel('Calendar year');ax.tick_params(axis='x',labelrotation=45);ax.grid(axis='y',color='#e5e5e5',lw=GRID_WIDTH)
def zero(ax):ax.set_ylim(bottom=0)
# E1
bench=[]
for b in [.0044,.01,.02,.05,.1,.2]:
    z=select('M1','none',b)
    for label,yy in [('2012–2013',[1,2]),('2014–2019',list(range(3,9)))]:
        num=z[[f'prim-infe-y{i}' for i in yy]].sum(axis=1)
        den=z[[f'nev-infe-y{i}' for i in yy]].sum(axis=1)
        rr=100*num/den.replace(0,np.nan)
        bench.append(dict(beta=b,period=label,mean=rr.mean(),sd=rr.std(),n=rr.notna().sum()))
pd.DataFrame(bench).to_csv(OUT/'E1_benchmark_data.csv',index=False)
fig,ax=plt.subplots(figsize=(8.3,4.6))
for period,color in [('2012–2013','#2878a9'),('2014–2019','#e5822a')]:
    vals=[q['mean'] for q in bench if q['period']==period]
    ax.plot(range(6),vals,'o-',color=color,lw=LINE_WIDTH,label=period)
ax.axhspan(8.9,19.6,color='#78aa99',alpha=.19,label='Artenie 2015–21 (95% UI)')
ax.axhspan(17.4,62.6,color='#e0bb81',alpha=.14,label='Carew historical (95% CI)')
ax.set_xticks(range(6),['0.0044','0.01','0.02','0.05','0.10','0.20']);ax.set_xlabel('β per eligible event');ax.set_ylabel('Primary incidence\n(per 100 never-infected\nsusceptible PY)');zero(ax);ax.grid(alpha=.14);ax.legend(frameon=False,fontsize=LEGEND_SIZE,loc='upper center',bbox_to_anchor=(.5,-.20),ncol=2);fig.tight_layout();save(fig,'E1_M1_six_beta_Irish_benchmark')
# E2
z=select('M1');fig,axs=plt.subplots(2,2,figsize=(10,7.5));ax=axs[0,0]
ax.plot(YEARS,annual(z,'sharing-acts'),'-o',lw=LINE_WIDTH,ms=MARKER_SIZE,color='#2878a9',label='Sharing events')
ax.plot(YEARS,annual(z,'infect-source-expo'),'-o',lw=LINE_WIDTH,ms=MARKER_SIZE,color='#e5822a',label='Infectious-source exposures')
ax.set_ylabel('Mean annual events / exposures');zero(ax)
r=ax.twinx();r.plot(YEARS,annual(z,'new-inf'),'-o',lw=LINE_WIDTH,ms=MARKER_SIZE,color='#8754ad',label='New infections');zero(r);r.spines['right'].set_visible(True);r.tick_params(axis='y',colors='#8754ad');r.set_ylabel('New infection episodes',color='#8754ad')
h1,l1=ax.get_legend_handles_labels();h2,l2=r.get_legend_handles_labels();fig.legend(h1+h2,l1+l2,fontsize=LEGEND_SIZE,frameon=False,loc='lower center',bbox_to_anchor=(.5,.015),ncol=3)
axs[0,1].plot(YEARS,annual(z,'prev-rate',100),'-o',lw=LINE_WIDTH,ms=MARKER_SIZE,color=colors['M1']);axs[0,1].set_ylabel('HCV prevalence (%)')
axs[1,0].plot(YEARS,annual(z,'prim-inc-rt'),'-o',lw=LINE_WIDTH,ms=MARKER_SIZE,color='#2878a9');axs[1,0].set_ylabel('Primary incidence\n(per 100 never-infected\nsusceptible PY)')
axs[1,1].plot(YEARS,annual(z,'trans-rt'),'-o',lw=LINE_WIDTH,ms=MARKER_SIZE,color='#8754ad');axs[1,1].set_ylabel('Transmissions per\ninfectious person-year')
for letter,a in zip('abcd',axs.flat):format_year(a);zero(a);a.text(-.08,1.06,letter,transform=a.transAxes,weight='normal')
fig.subplots_adjust(left=.14,right=.97,bottom=.17,top=.93,wspace=.75,hspace=.42);save(fig,'E2_M1_eight_year_checks_beta_0_10')
# E3
fig,axs=plt.subplots(1,2,figsize=(10,5.0))
for m in colors:
    z=select(m,'none' if m=='M1' else 'high')
    axs[0].plot(YEARS,annual(z,'prev-rate',100),'-o',lw=LINE_WIDTH,ms=MARKER_SIZE,color=colors[m],label=m)
    axs[1].plot(YEARS,annual(z,'prim-inc-rt'),'-o',lw=LINE_WIDTH,ms=MARKER_SIZE,color=colors[m],label=m)
axs[0].set_ylabel('HCV prevalence (%)');axs[1].set_ylabel('Primary incidence\n(per 100 never-infected\nsusceptible PY)')
for a in axs:format_year(a);zero(a)
fig.legend(*axs[1].get_legend_handles_labels(),frameon=False,ncol=5,fontsize=LEGEND_SIZE,loc='lower center');fig.tight_layout(rect=[0,.12,1,1],w_pad=3);save(fig,'E3_M1_M5_eight_year_epidemiological_context_beta_0_10')
# E4
fig,axs=plt.subplots(2,2,figsize=(10,7.6))
for ax,m in zip(axs.flat,['M2','M3','M4','M5']):
    z=select(m,'high');gs=['outer','inner'] if m=='M2' else ['outer','inner','core']
    for j,g in enumerate(gs):ax.bar(j,100*z[f'count-{g}-agents'].mean()/1001,color=gcolors[g],width=.62)
    twin=ax.twinx();twin.scatter(range(len(gs)),[z[f'mean-degree-{g}'].mean() for g in gs],color='#333333',marker='D',s=MARKER_SIZE**2,zorder=5)
    twin.set_ylim(bottom=0);twin.set_ylabel('Mean realised degree');twin.spines['right'].set_visible(True)
    ax.set_ylim(0,100);ax.set_ylabel('Population share (%)');ax.set_xticks(range(len(gs)),[g.title() for g in gs]);ax.grid(axis='y',alpha=.13);ax.text(.02,.96,m,transform=ax.transAxes,weight='normal',va='top')
fig.legend(handles=[Patch(color=gcolors[g],label=g.title()) for g in ['outer','inner','core']]+[Line2D([0],[0],marker='D',linestyle='None',color='#333',label='Realised degree')],loc='lower center',ncol=4,frameon=False)
fig.subplots_adjust(left=.09,right=.90,top=.96,bottom=.13,wspace=.43,hspace=.27);save(fig,'E4_FGHI_group_composition_and_realised_degree_beta_0_10')
# E5
fig,axs=plt.subplots(1,2,figsize=(10,5.0))
for j,g in enumerate(['outer','inner','core']):
    heights=[select(m,'high')[f'count-{g}-agents'].mean() for m in ['M2','M3','M4','M5']]
    axs[0].bar(np.arange(4)+(j-1)*.24,heights,width=.24,color=gcolors[g],label=g.title())
axs[0].set_xticks(range(4),['M2','M3','M4','M5']);axs[0].set_ylabel('Mean group size');axs[0].legend(frameon=False,loc='upper center',bbox_to_anchor=(.5,-.15),ncol=3);axs[0].grid(axis='y',alpha=.13);zero(axs[0])
for m in ['M2','M3','M4','M5']:
    vals=[select(m,h)['proportion-cross-links'].mean() for h in ['none','low','medium','high']]
    axs[1].plot(range(4),vals,'o-',lw=LINE_WIDTH,color=colors[m],label=m)
axs[1].set_xticks(range(4),['No','Low','Medium','High']);axs[1].set_ylabel('Proportion cross-group links');axs[1].legend(frameon=False,loc='upper center',bbox_to_anchor=(.5,-.15),ncol=4);axs[1].grid(alpha=.13);zero(axs[1]);fig.tight_layout(w_pad=3);save(fig,'E5_FGHI_structural_checks_snapshots_beta_0_10')
# E6
levels=['none','low','medium','high'];z=d[(d['model-version']=='M3') & np.isclose(d.beta,BETA)];summary=z.groupby('homophily-level')[linkcols].mean().reindex(levels)
assert z.groupby('homophily-level').size().reindex(levels).eq(100).all()
summary.to_csv(OUT/'E6_M3_homophily_link_composition_beta_0_10.csv')
fig,ax=plt.subplots(figsize=(8.4,5));x=np.arange(4);bottom=np.zeros(4)
for col,color,label in zip(linkcols,['#2878a9','#e5822a','#8754ad','#a5adb5'],['Outer–outer','Inner–inner','Core–core','Cross-group']):
    vals=summary[col].to_numpy()*100;ax.bar(x,vals,bottom=bottom,width=.66,color=color,label=label,edgecolor='white',linewidth=.6)
    for i,v in enumerate(vals):
        if v>8:ax.text(i,bottom[i]+v/2,f'{v:.1f}%',ha='center',va='center',fontsize=TICK_LABEL_SIZE,color='white' if col!='proportion-cross-links' else '#26313c')
    bottom+=vals
ax.set_xticks(x,['No','Low','Medium','High']);ax.set_ylim(0,100);ax.set_ylabel('Share of realised network links (%)');ax.set_xlabel('Homophily setting');ax.grid(axis='y',alpha=.15);ax.set_axisbelow(True);ax.legend(ncol=2,frameon=False,loc='upper center',bbox_to_anchor=(.5,-.16));fig.tight_layout();save(fig,'E6_M3_homophily_implementation_beta_0_10')
# Diagnostic summaries
checks=[]
for m in ['M1','M2','M3','M4','M5']:
    z=select(m,'none' if m=='M1' else 'high')
    checks.append({'model':m,'homophily':'none' if m=='M1' else 'high','prevalence_2012_pct':annual(z,'prev-rate',100)[0],'prevalence_2019_pct':annual(z,'prev-rate',100)[-1], 'primary_incidence_2012':annual(z,'prim-inc-rt')[0],'primary_incidence_2019':annual(z,'prim-inc-rt')[-1],'new_infections_2012':annual(z,'new-inf')[0],'new_infections_2019':annual(z,'new-inf')[-1]})
pd.DataFrame(checks).to_csv(OUT/'E3_key_outcomes.csv',index=False)
struct=[]
for m in ['M2','M3','M4','M5']:
 for h in levels:
    z=select(m,h);struct.append({'model':m,'homophily':h,'n':len(z),'cross_group_link_share':z['proportion-cross-links'].mean(), 'outer_agents':z['count-outer-agents'].mean(),'inner_agents':z['count-inner-agents'].mean(),'core_agents':z['count-core-agents'].mean()})
pd.DataFrame(struct).to_csv(OUT/'structural_checks_summary.csv',index=False)
(OUT/'README.txt').write_text('Source: original 12,000-run NetLogo BehaviorSpace CSV. Renamed item 0–7 annual reporters to -y1 through -y8; no artificial initial-year observations. E1–E6 all generated. All y-axes start at zero; annual x-axes use 2012–2019. M1 has no homophily, so none is used as the baseline. M2 has no core. Structural reporter snapshots are at simulation end. All outputs are simulation diagnostics, not independent validation.\n',encoding='utf-8')
print('DONE',d.shape, 'renamed',sum(k!=v for k,v in rename.items()))
print(pd.DataFrame(bench).to_string(index=False))
print(pd.DataFrame(checks).to_string(index=False))
print(summary.to_string())


# E7–E9: paired Monte Carlo comparisons at beta=0.10.
# Seed pairing is verified from run-seed, not assumed from row order.
from scipy.stats import t as student_t

OUTCOMES = {
    'primary_incidence_per_100_never_infected_PY': ('prim-inc-rt', 1.0, 'rate'),
    'prevalence_percent': ('prev-rate', 100.0, 'rate'),
    'primary_infections': ('prim-infe', 1.0, 'count'),
    'all_new_infection_episodes': ('new-inf', 1.0, 'count'),
}
SEED = 'run-seed'
levels = ['none', 'low', 'medium', 'high']
sub = d[np.isclose(pd.to_numeric(d['beta']), BETA)].copy()
assert sub.groupby(['model-version','homophily-level'])[SEED].nunique().eq(100).all(), '100 distinct seeds required per cell'
assert sub.groupby(['model-version','homophily-level',SEED]).size().eq(1).all(), 'Duplicate seeds within cells'
assert sub.groupby(SEED).size().eq(20).all(), 'All five models and four homophily levels must share each seed'

# This is a Monte Carlo CI for the paired mean difference (not a clinical CI).
# Relative % is ratio of paired sample means; its CI uses paired bootstrap resampling.
RNG = np.random.default_rng(20261119)
BOOTSTRAPS = 10000

def compare_pairs(left, right, outcome, period, contrast):
    joined = left[[SEED,'value']].merge(right[[SEED,'value']], on=SEED, suffixes=('_left','_right'), validate='one_to_one')
    x = joined['value_left'].to_numpy(dtype=float)
    y = joined['value_right'].to_numpy(dtype=float)
    valid = np.isfinite(x) & np.isfinite(y)
    x, y = x[valid], y[valid]
    n = len(x)
    if n < 2:
        raise ValueError(f'Insufficient matched replicates for {contrast}: {n}')
    delta = x-y
    mean_delta = float(delta.mean())
    half = float(student_t.ppf(.975,n-1)*delta.std(ddof=1)/np.sqrt(n))
    reference = float(y.mean())
    rel = 100*mean_delta/reference if reference != 0 else np.nan
    inds = RNG.integers(0,n,size=(BOOTSTRAPS,n))
    boot_delta = delta[inds].mean(axis=1)
    boot_reference = y[inds].mean(axis=1)
    boot_rel = np.divide(100*boot_delta,boot_reference,out=np.full(BOOTSTRAPS,np.nan),where=boot_reference!=0)
    rel_ci = np.nanpercentile(boot_rel,[2.5,97.5]) if np.isfinite(boot_rel).any() else [np.nan,np.nan]
    return dict(contrast=contrast,outcome=outcome,period=period,n_pairs=n,
                comparison_mean=float(x.mean()),reference_mean=reference,
                absolute_difference=mean_delta,absolute_CI95_lower=mean_delta-half,
                absolute_CI95_upper=mean_delta+half,relative_difference_pct=rel,
                relative_CI95_lower_pct=float(rel_ci[0]),relative_CI95_upper_pct=float(rel_ci[1]),
                CI_method_absolute='paired t Monte Carlo 95% CI',
                CI_method_relative='paired bootstrap percentile 95% CI (10000 resamples)')

def values_for(model,hom,stem,mult,years,kind):
    z = sub[(sub['model-version']==model)&(sub['homophily-level']==hom)].copy()
    cols=[f'{stem}-y{j}' for j in years]
    if kind=='count':
        z['value']=z[cols].sum(axis=1)*mult
    elif len(years)==1:
        z['value']=z[cols[0]]*mult
    elif stem=='prim-inc-rt':
        # For a pooled primary-incidence rate, sum infections and never-infected PY first.
        numerator=z[[f'prim-infe-y{j}' for j in years]].sum(axis=1)
        denominator=z[[f'nev-infe-y{j}' for j in years]].sum(axis=1)
        z['value']=100*numerator/denominator.replace(0,np.nan)
    else:
        # Eight-year mean of annual prevalence percentages.
        z['value']=z[cols].mean(axis=1)*mult
    return z[[SEED,'value']]

results=[]
periods=[(str(2011+y),[y]) for y in range(1,9)]+[('2012-2019',[1,2,3,4,5,6,7,8])]
for outcome,(stem,mult,kind) in OUTCOMES.items():
    for period,years in periods:
        # Model comparisons: each homophily level vs M1's no-homophily baseline.
        base=values_for('M1','none',stem,mult,years,kind)
        for model in ['M2','M3','M4','M5']:
            for hom in levels:
                comparison=values_for(model,hom,stem,mult,years,kind)
                rec=compare_pairs(comparison,base,outcome,period,f'{model}({hom}) minus M1(none)')
                rec.update(comparison_type='model_minus_M1',model=model,homophily=hom)
                results.append(rec)
        # Homophily comparisons within model: high minus none.
        for model in ['M2','M3','M4','M5']:
            high=values_for(model,'high',stem,mult,years,kind)
            none=values_for(model,'none',stem,mult,years,kind)
            rec=compare_pairs(high,none,outcome,period,f'{model} high minus none')
            rec.update(comparison_type='high_minus_none',model=model,homophily='high-minus-none')
            results.append(rec)

paired=pd.DataFrame(results)
paired.to_csv(OUT/'E7_E9_paired_95CI_absolute_relative_all_outcomes.csv',index=False)
paired[paired.period=='2019'].to_csv(OUT/'E7_E9_paired_95CI_2019.csv',index=False)
paired[paired.period=='2012-2019'].to_csv(OUT/'E7_E9_paired_95CI_2012_2019.csv',index=False)
paired[paired.period.isin([str(y) for y in range(2012,2020)])].to_csv(OUT/'E7_E9_paired_95CI_annual.csv',index=False)

# E7: Model-minus-M1 absolute differences and paired 95% CIs in 2019.
# E8: Model-minus-M1 relative differences and paired 95% CIs in 2019.
# E9: High-minus-none homophily effects with paired 95% CIs in 2019.
for name,comparison_type,metric,lo,hi in [
    ('E7_model_minus_M1_absolute_2019','model_minus_M1','absolute_difference','absolute_CI95_lower','absolute_CI95_upper'),
    ('E8_model_minus_M1_relative_2019','model_minus_M1','relative_difference_pct','relative_CI95_lower_pct','relative_CI95_upper_pct'),
    ('E9_homophily_high_minus_none_absolute_2019','high_minus_none','absolute_difference','absolute_CI95_lower','absolute_CI95_upper'),
]:
    fig,axs=plt.subplots(2,2,figsize=(10,8))
    for ax,(outcome,(_,_,_)) in zip(axs.flat,OUTCOMES.items()):
        z=paired[(paired.period=='2019')&(paired.outcome==outcome)&(paired.comparison_type==comparison_type)]
        if comparison_type=='model_minus_M1':
            # Primary model comparison is high homophily, as in E3.
            z=z[z.homophily=='high'].sort_values('model')
        else:
            z=z.sort_values('model')
        x=np.arange(len(z))
        val=z[metric].to_numpy(float)
        low=val-z[lo].to_numpy(float)
        high=z[hi].to_numpy(float)-val
        ax.errorbar(x,val,yerr=np.vstack([low,high]),fmt='o',capsize=4,color='#2878a9',lw=LINE_WIDTH,ms=MARKER_SIZE)
        ax.axhline(0,color='#444',lw=.9)
        ax.set_xticks(x,z.model.tolist());ax.set_xlim(-.6,len(z)-.4)
        ax.set_title({'primary_incidence_per_100_never_infected_PY':'Primary incidence\n(per 100 never-infected\nsusceptible PY)', 'prevalence_percent':'HCV prevalence (%)', 'primary_infections':'Primary infections', 'all_new_infection_episodes':'All new infection episodes'}[outcome],fontsize=TITLE_SIZE)
        ax.set_ylabel('Difference (%)' if metric=='relative_difference_pct' else 'Absolute difference')
        ax.grid(axis='y',alpha=.16)
        # Difference plots must include zero but can legitimately extend below it.
        ax.set_ylim(min(0,float(np.nanmin(z[lo])))*1.15 if np.nanmin(z[lo])<0 else -0.1,
                    max(0,float(np.nanmax(z[hi])))*1.15 if np.nanmax(z[hi])>0 else 0.1)
    fig.suptitle({'E7_model_minus_M1_absolute_2019':'Absolute differences from M1', 'E8_model_minus_M1_relative_2019':'Relative differences from M1', 'E9_homophily_high_minus_none_absolute_2019':'High minus no homophily'}[name]+' | β = 0.10 | 100 paired seeds',fontsize=TITLE_SIZE)
    fig.tight_layout(rect=[0,0,1,.96]);save(fig,name)

(OUT/'E7_E9_README.txt').write_text(
    'E7-E9 paired Monte Carlo comparisons at beta=0.10; 100 matched run-seeds per cell.\n'
    'E7: absolute differences (M2-M5 high homophily minus M1 none), 2019.\n'
    'E8: relative differences as 100*(mean comparison - mean reference)/mean reference, 2019.\n'
    'E9: high-minus-none homophily effects within M2-M5, 2019.\n'
    'CSV contains all four homophily levels for model-vs-M1 and all years plus 2012-2019 aggregate.\n'
    'Counts are summed over 2012-2019; prevalence is mean annual percentage; primary incidence is\n'
    '100 * summed primary infections / summed never-infected person-years, per replicate.\n'
    'Absolute 95% CI: paired t interval for the mean difference.\n'
    'Relative 95% CI: 10000 paired bootstrap resamples of the ratio of mean difference to mean reference.\n'
    'Same random seed does not guarantee perfect common-random-number synchronisation after model divergence.\n'
    'Difference-plot y axes include zero and negative differences; annual outcome y axes begin at zero.\n',
    encoding='utf-8')
print('Paired analysis complete:',len(paired),'rows')
print(paired[(paired.period=='2019')&(paired.outcome=='primary_incidence_per_100_never_infected_PY') & ((paired.homophily=='high')|(paired.comparison_type=='high_minus_none'))][['contrast','absolute_difference','absolute_CI95_lower','absolute_CI95_upper','relative_difference_pct','relative_CI95_lower_pct','relative_CI95_upper_pct']].to_string(index=False))


# In[ ]:


#Main Comparisons
# Dependencies: pandas numpy scipy matplotlib openpyxl.

import sys, re
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy.stats import t


# Excel workbook
p = Path(
    r"HCV_full_comparison.xlsx"
)

# Directory for figures and tables
out = Path(
    r"Main Comparison Beta 0.10 revised"
)

if len(sys.argv) >= 3 and not sys.argv[1].startswith('-') and not sys.argv[2].startswith('-'):
    p, out = Path(sys.argv[1]), Path(sys.argv[2])
root = out

if not p.is_file():
    raise FileNotFoundError(f"Cannot find Excel file: {p}")

print("Excel file found:", p)
print("Results will be saved to:", out)

root = out
if not p.exists():
 raise FileNotFoundError(f"Cannot find Excel file: {p}")
src = p
(root/'figures').mkdir(parents=True,exist_ok=True)
(root/'tables').mkdir(parents=True,exist_ok=True)
d=pd.read_excel(src);d.columns=[str(c).replace('[','').replace(']','').strip() for c in d.columns];d=d.rename(columns={'model-version':'model','homophily-level':'homophily'})
betas=[.1]; homs=['none','low','medium','high'];models=['M1','M2','M3','M4','M5']; years=range(1,9)
beta_colors={.0044:'#2878a9',.01:'#e5822a',.02:'#248a49',.05:'#c7473e',.1:'#8754ad',.2:'#8c564b'}
metrics={'HCV prevalence (%)':('prev-rate-y{}',100),'Primary incidence (per 100 never-infected susceptible PY)':('prim-inc-rt-y{}',1),'All-infection incidence (per 100 susceptible PY)':('inc-rate-y{}',1),'Infectious-source exposures':('infect-source-expo-y{}',1),'Transmission rate per infectious PY (lambda)':('trans-rt-y{}',1)}
cohorts={'Seeded two-year secondary infections':'mean-secondary-infections-two-year-seeded-year0','Incident two-year secondary infections':'mean-secondary-infections-two-year-incident','Combined two-year secondary infections':'mean-secondary-infections-two-year-cohort'}
contrasts=[('M2','M1'),('M3','M1'),('M4','M1'),('M5','M1'),('M3','M2'),('M4','M3'),('M5','M4')]
assert len(d)==12000 and d.groupby(['model','homophily','beta']).size().eq(100).all()
# Only the selected benchmark-informed beta enters the main comparison.
d=d[np.isclose(d['beta'],0.10)].copy()
assert len(d)==2000
assert not d.duplicated(['model','homophily','beta','replicate-id']).any()
assert d['step'].eq(2912).all()
assert all(all(p.format(y) in d for y in years) for p,s in metrics.values())
assert all(c in d for c in cohorts.values())
# M1 must be the identical non-assortative reference for all homophily labels.
m1=d[d.model=='M1'].set_index(['beta','replicate-id','homophily'])
for h in homs[1:]:
 for metric,(pat,_) in metrics.items():
  for y in years:
   a=m1.xs('none',level='homophily')[pat.format(y)].sort_index()
   b=m1.xs(h,level='homophily')[pat.format(y)].sort_index()
   assert np.allclose(a,b,equal_nan=True),f'M1 not identical: {h} {metric} {y}'
for name,col in cohorts.items():
 for h in homs[1:]:
  assert np.allclose(m1.xs('none',level='homophily')[col].sort_index(),m1.xs(h,level='homophily')[col].sort_index(),equal_nan=True)

def stats(v):
 v=np.asarray(v,float);v=v[np.isfinite(v)];n=len(v)
 if n<2:return n,np.nan,np.nan,np.nan
 mu=v.mean();margin=t.ppf(.975,n-1)*v.std(ddof=1)/np.sqrt(n)
 return n,mu,mu-margin,mu+margin

raw=[];pairs=[]
for metric,(pat,scale) in metrics.items():
 for beta in betas:
  for h in homs:
   z=d[(d.beta==beta)&(d.homophily==h)].set_index(['model','replicate-id'])
   for y in years:
    c=pat.format(y)
    for m in models:
     n,mean,lo,hi=stats(z.loc[m,c].to_numpy()*scale)
     raw.append([metric,beta,h,m,2011+y,n,mean,lo,hi])
    for m,ref in contrasts:
     a=z.loc[m,c].sort_index();b=z.loc[ref,c].sort_index();assert a.index.equals(b.index)
     n,mean,lo,hi=stats((a-b).to_numpy()*scale)
     reference=b.mean()*scale
     pairs.append([metric,beta,h,m,ref,2011+y,n,mean,lo,hi,100*mean/reference if reference!=0 else np.nan])
raw=pd.DataFrame(raw,columns=['outcome','beta','homophily','model','year','n','mean','mc95_low','mc95_high'])
pairs=pd.DataFrame(pairs,columns=['outcome','beta','homophily','model','reference','year','n_pairs','paired_mean_difference','mc95_low','mc95_high','relative_difference_pct'])
raw.to_csv(root/'tables'/'annual_outcomes.csv',index=False);pairs.to_csv(root/'tables'/'annual_paired_differences.csv',index=False)
cohort_raw=[];cohort_pairs=[]
for metric,c in cohorts.items():
 for beta in betas:
  for h in homs:
   z=d[(d.beta==beta)&(d.homophily==h)].set_index(['model','replicate-id'])
   for m in models:
    n,mean,lo,hi=stats(z.loc[m,c].to_numpy());cohort_raw.append([metric,beta,h,m,n,mean,lo,hi])
   for m,ref in contrasts:
    a=z.loc[m,c].sort_index();b=z.loc[ref,c].sort_index();assert a.index.equals(b.index)
    n,mean,lo,hi=stats((a-b).to_numpy());cohort_pairs.append([metric,beta,h,m,ref,n,mean,lo,hi])
pd.DataFrame(cohort_raw,columns=['outcome','beta','homophily','model','n','mean','mc95_low','mc95_high']).to_csv(root/'tables'/'secondary_infection_cohort_outcomes.csv',index=False)
pd.DataFrame(cohort_pairs,columns=['outcome','beta','homophily','model','reference','n_pairs','paired_mean_difference','mc95_low','mc95_high']).to_csv(root/'tables'/'secondary_infection_paired_differences.csv',index=False)
# Within-model homophily comparisons, matched by replicate ID; M1 excluded.
hom_pairs=[]
for metric,(pat,scale) in metrics.items():
 for beta in betas:
  for m in models[1:]:
   z=d[(d.beta==beta)&(d.model==m)].set_index(['homophily','replicate-id'])
   for h in homs[1:]:
    for y in years:
     c=pat.format(y);a=z.loc[h,c].sort_index();b=z.loc['none',c].sort_index();assert a.index.equals(b.index)
     n,mean,lo,hi=stats((a-b).to_numpy()*scale)
     hom_pairs.append([metric,beta,m,h,'none',2011+y,n,mean,lo,hi])
pd.DataFrame(hom_pairs,columns=['outcome','beta','model','homophily','reference_homophily','year','n_pairs','paired_mean_difference','mc95_low','mc95_high']).to_csv(root/'tables'/'within_model_homophily_differences.csv',index=False)
# Model network outcomes are supplementary, not model checks.
network={'Connected components':'comp-count-y{}','Partnerships formed':'partn-formed-y{}','Partnerships dissolved':'partn-diss-y{}'}
network_rows=[]
for metric,pat in network.items():
 for beta in betas:
  for h in homs:
   z=d[(d.beta==beta)&(d.homophily==h)].set_index(['model','replicate-id'])
   for y in years:
    for m in models:
     n,mu,lo,hi=stats(z.loc[m,pat.format(y)].to_numpy());network_rows.append([metric,beta,h,m,2011+y,n,mu,lo,hi])
pd.DataFrame(network_rows,columns=['outcome','beta','homophily','model','year','n','mean','mc95_low','mc95_high']).to_csv(root/'tables'/'supplementary_network_outcomes.csv',index=False)
# Clean, compact manuscript panels: model/contrast rows, homophily columns.

# Figure arrangement: beta rows, homophily columns, coloured model trajectories.
# All annual plots show 2012–2019 only; no initial-condition observation.
model_colors={'M1':'#162d46','M2':'#d16a38','M3':'#198579','M4':'#8056a3','M5':'#a57d22'}
model_styles={'M1':'-','M2':'--','M3':'-.','M4':':','M5':(0,(5,1,1,1))}
model_markers={'M1':'o','M2':'s','M3':'^','M4':'D','M5':'v'}
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':12,'axes.labelsize':13,'axes.titlesize':13,'xtick.labelsize':11,'ytick.labelsize':11,'legend.fontsize':11,'axes.linewidth':.9,'savefig.dpi':550,'pdf.fonttype':42,'ps.fonttype':42,'axes.spines.top':False,'axes.spines.right':False,'savefig.facecolor':'white'})
def slug(x):return re.sub('[^a-z0-9]+','_',x.lower().replace('never-infected susceptible py','never-infected py')).strip('_')
def save(fig,name):
 fig.savefig(root/'figures'/(name+'.pdf'),bbox_inches='tight')
 fig.savefig(root/'figures'/(name+'.png'),dpi=550,bbox_inches='tight')
 plt.close(fig)
def make_panels(data,metric,kind,filename,ylab):
 fig,axs=plt.subplots(2,2,figsize=(8.0,6.8),sharex=True,sharey=True)
 axs=axs.ravel()
 fig.subplots_adjust(left=.18,right=.97,top=.94,bottom=.19,wspace=.20,hspace=.28)
 if kind=='raw':
  series=[(m,m,None) for m in models]
 elif kind=='m1':
  series=[(m+' − M1',m,'M1') for m in models[1:]]
 else:
  series=[(m+' − '+ref,m,ref) for m,ref in contrasts[4:]]
 for j,h in enumerate(homs):
  ax=axs[j]
  if kind!='raw':ax.axhline(0,color='#666666',lw=.8,zorder=1)
  for label,m,ref in series:
   q=data[(data.outcome==metric)&np.isclose(data.beta,.1)&(data.homophily==h)&(data.model==m)]
   if ref is not None:q=q[q.reference==ref]
   q=q.sort_values('year')
   if q.empty:continue
   x=q.year.to_numpy(float)-2011
   val=q['mean'].to_numpy(float) if kind=='raw' else q['paired_mean_difference'].to_numpy(float)
   ax.plot(x,val,color=model_colors[m],ls=model_styles[m],marker=model_markers[m],ms=4.5,lw=2.0,label=label,zorder=3)
   if kind!='raw':
    ax.fill_between(x,q.mc95_low.to_numpy(float),q.mc95_high.to_numpy(float),color=model_colors[m],alpha=.12,zorder=2)
  ax.set_title(('No' if h=='none' else h.capitalize())+' homophily',fontsize=13,weight='bold',pad=9)
  ax.set_xlim(1,8);ax.margins(x=0);ax.set_xticks(range(1,9))
  ax.grid(axis='y',color='#e5e5e5',lw=.6)
  ax.tick_params(axis='both',labelsize=11,length=3)
 fig.supylabel(ylab.replace('never-infected susceptible PY', 'never-infected\nsusceptible PY').replace(' (per ', '\n(per ').replace(': ', ':\n', 1),x=.025,fontsize=13)
 fig.supxlabel('Simulation year',y=.105,fontsize=13)
 if kind=='direct':
  handles=[plt.Line2D([0],[0],color=model_colors[m],ls=model_styles[m],marker=model_markers[m],lw=2.0,ms=4.5,label=m+' − '+r) for m,r in contrasts[4:]]
 else:
  handles=[plt.Line2D([0],[0],color=model_colors[m],ls=model_styles[m],marker=model_markers[m],lw=2.0,ms=4.5,label=m if kind=='raw' else m+' − M1') for m in models if kind=='raw' or m!='M1']
 fig.legend(handles=handles,loc='lower center',bbox_to_anchor=(.55,.015),ncol=min(5,len(handles)),frameon=False,fontsize=11)
 save(fig,filename)
for metric in metrics:
 make_panels(raw,metric,'raw','annual_'+slug(metric),metric)
 make_panels(pairs,metric,'m1','paired_vs_M1_'+slug(metric),'Difference from M1: '+metric)
 make_panels(pairs,metric,'direct','direct_contrasts_'+slug(metric),'Paired model difference: '+metric)
# Within-model homophily differences, four model panels at beta 0.10.
hom_df=pd.DataFrame(hom_pairs,columns=['outcome','beta','model','homophily','reference_homophily','year','n_pairs','paired_mean_difference','mc95_low','mc95_high'])
hom_colors={'low':'#4785a9','medium':'#d1803c','high':'#7d58a6'}
for metric in metrics:
 fig,axs=plt.subplots(2,2,figsize=(8.0,6.8),sharex=True,sharey=True)
 axs=axs.ravel()
 fig.subplots_adjust(left=.18,right=.97,top=.94,bottom=.19,wspace=.20,hspace=.28)
 for j,m in enumerate(models[1:]):
  ax=axs[j];ax.axhline(0,color='#666',lw=.8)
  for h in homs[1:]:
   q=hom_df[(hom_df.outcome==metric)&(hom_df.model==m)&(hom_df.homophily==h)].sort_values('year')
   x=q.year.to_numpy()-2011
   ax.plot(x,q.paired_mean_difference,color=hom_colors[h],lw=2.0,marker='o',ms=4.5,label=h.title()+' − No homophily')
   ax.fill_between(x,q.mc95_low.to_numpy(),q.mc95_high.to_numpy(),color=hom_colors[h],alpha=.12)
  ax.set_title(m,weight='bold')
  ax.set_xlim(1,8);ax.margins(x=0);ax.set_xticks(range(1,9));ax.grid(axis='y',alpha=.2)
 fig.supylabel('Homophily difference:\n'+metric.replace('never-infected susceptible PY', 'never-infected\nsusceptible PY').replace(' (per ', '\n(per '),x=.025,fontsize=13)
 fig.supxlabel('Simulation year',y=.105)
 handles, labels = axs[0].get_legend_handles_labels()
 fig.legend(handles, labels, loc='lower center',bbox_to_anchor=(.55,.015),ncol=2,frameon=False,fontsize=11)
 save(fig,'homophily_'+slug(metric))
last=pairs[pairs.year.isin([2012,2019])]
last.to_csv(root/'tables'/'selected_year_2012_2019_paired_differences.csv',index=False)
(root/'README.txt').write_text('Main comparison uses beta = 0.10 ONLY, with four homophily panels. X-axis is simulation Years 1–8 (calendar 2012–2019); no invented Year 0 observation. All CSV tables are restricted to beta 0.10. M1 is an identical reference across homophily labels, not independent replications. Matched-replicate paired differences use t-based 95% Monte Carlo intervals. PDF vector and PNG 550 dpi.\n')
print('Saved',len(list((root/'figures').glob('*.pdf'))),'figures')


# In[7]:


"""Generate complete beta=0.10 paired Monte Carlo comparison tables (Years 1–8).

Install: pip install pandas numpy scipy openpyxl
Run: python generate_hcv_beta010_paired_tables.py "C:\\path\\HCV_full_comparison.xlsx" "C:\\path\\results"
Or edit INPUT_FILE and OUTPUT_DIR below and run in Jupyter / Spyder.

Input must contain one row per (model-version, homophily-level, beta, replicate-id),
with annual columns prev-rate-y1 ... trans-rt-y8.
"""
from pathlib import Path
import sys
import numpy as np
import pandas as pd
from scipy.stats import t
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter

# Edit these two paths, OR pass them as command-line arguments.
INPUT_FILE = Path(r"C:\Users\Seun.Ale\Downloads\HCV_full_comparison_model_checks\HCV_full_comparison.xlsx")
OUTPUT_DIR = Path(r"C:\Users\Seun.Ale\Downloads\Full Model Comparison Beta 0.10")
BETA = 0.10
BOOTSTRAP_REPS = 2000
HOMOPHILY = ['none', 'low', 'medium', 'high']
CONTRASTS = [('M2','M1'), ('M3','M1'), ('M4','M1'), ('M5','M1'),
             ('M3','M2'), ('M4','M3'), ('M5','M4')]
METRICS = {
    'Prevalence': ('prev-rate-y{}', 100.0, 'percentage points'),
    'Primary incidence': ('prim-inc-rt-y{}', 1.0, 'per 100 never-infected susceptible PY'),
    'All-infection incidence': ('inc-rate-y{}', 1.0, 'per 100 susceptible PY'),
    'Infectious-source exposures': ('infect-source-expo-y{}', 1.0, 'exposure events'),
    'Transmission rate lambda': ('trans-rt-y{}', 1.0, 'per infectious PY'),
}


def read_source(path):
    if not path.is_file():
        raise FileNotFoundError(f"Input not found: {path}\nEdit INPUT_FILE to the exact path.")
    if path.suffix.lower() in ('.xlsx', '.xlsm'):
        df = pd.read_excel(path)
    elif path.suffix.lower() == '.csv':
        df = pd.read_csv(path)
    else:
        raise ValueError('Input must be .xlsx, .xlsm, or .csv')
    df.columns = [str(c).replace('[','').replace(']','').strip() for c in df.columns]
    df = df.rename(columns={'model-version':'model', 'homophily-level':'homophily'})
    required = {'model','homophily','beta','replicate-id'} | {
        pat.format(y) for pat,_,_ in METRICS.values() for y in range(1,9)
    }
    missing = sorted(required - set(df.columns))
    if missing:
        raise ValueError('Missing input columns: ' + ', '.join(missing))
    df['beta'] = pd.to_numeric(df['beta'], errors='raise')
    df['model'] = df['model'].astype(str).str.strip()
    df['homophily'] = df['homophily'].astype(str).str.strip().str.lower()
    df = df.loc[np.isclose(df['beta'], BETA)].copy()
    if df.empty:
        raise ValueError('No beta=0.10 rows found in source.')
    key = ['model','homophily','replicate-id']
    if df.duplicated(key).any():
        raise ValueError('Duplicate model/homophily/replicate-id combinations at beta=0.10.')
    return df


def paired_statistics(a, b, seed):
    """Paired t CI for absolute mean difference; paired bootstrap CI for ratio of means."""
    a = np.asarray(a, dtype=float)
    b = np.asarray(b, dtype=float)
    valid = np.isfinite(a) & np.isfinite(b)
    a, b = a[valid], b[valid]
    n = len(a)
    if n < 2:
        raise ValueError(f'Only {n} finite matched pairs; need at least 2.')
    diff = a - b
    delta = float(diff.mean())
    half = float(t.ppf(.975, n-1) * diff.std(ddof=1) / np.sqrt(n))
    am, bm = float(a.mean()), float(b.mean())
    rel = 100 * delta / bm if bm != 0 else np.nan
    if bm != 0:
        rng = np.random.default_rng(seed)
        indices = rng.integers(0, n, size=(BOOTSTRAP_REPS, n))
        boot_a = a[indices].mean(axis=1)
        boot_b = b[indices].mean(axis=1)
        boot_rel = np.divide(100*(boot_a-boot_b), boot_b,
                             out=np.full(BOOTSTRAP_REPS, np.nan), where=boot_b != 0)
        rel_low, rel_high = np.nanpercentile(boot_rel, [2.5, 97.5])
    else:
        rel_low, rel_high = np.nan, np.nan
    return n, bm, am, delta, delta-half, delta+half, rel, float(rel_low), float(rel_high)


def fmt_signed(x, decimals=4):
    return f'{x:+.{decimals}f}' if np.isfinite(x) else 'NA'


def compute(df):
    rows = []
    for outcome, (pattern, scale, unit) in METRICS.items():
        for hom in HOMOPHILY:
            for model, reference in CONTRASTS:
                for year in range(1, 9):
                    col = pattern.format(year)
                    # M1 is non-assortative and identical under all homophily labels.
                    # Always use its 'none' rows as the single common reference.
                    ref_hom = 'none' if reference == 'M1' else hom
                    a = df.loc[(df.model == model) & (df.homophily == hom),
                               ['replicate-id', col]].set_index('replicate-id')[col]
                    b = df.loc[(df.model == reference) & (df.homophily == ref_hom),
                               ['replicate-id', col]].set_index('replicate-id')[col]
                    if a.empty or b.empty:
                        raise ValueError(f'Missing data: {outcome}, {hom}, {model}-{reference}, Year {year}')
                    if not a.index.is_unique or not b.index.is_unique:
                        raise ValueError('Replicate identifiers must be unique within each scenario.')
                    if set(a.index) != set(b.index):
                        raise ValueError(f'Unmatched replicate IDs: {hom} {model}-{reference} Year {year}')
                    a = a.sort_index().to_numpy(dtype=float) * scale
                    b = b.sort_index().to_numpy(dtype=float) * scale
                    # Stable, reproducible bootstrap seed unique to each comparison.
                    seed = 20261121 + len(rows)
                    n, ref_mean, model_mean, delta, lo, hi, rel, rlo, rhi = paired_statistics(a,b,seed)
                    rows.append({
                        'Outcome':outcome, 'Unit':unit, 'Beta':BETA,
                        'Homophily':('No homophily' if hom=='none' else hom.title()), 'Model':model, 'Reference':reference,
                        'Simulation year':year, 'Calendar year':2011+year, 'N paired':n,
                        'Reference mean':ref_mean, 'Model mean':model_mean,
                        'Absolute paired difference':delta, 'Absolute MC95 lower':lo,
                        'Absolute MC95 upper':hi, 'Relative difference (%)':rel,
                        'Relative MC95 lower (%)':rlo, 'Relative MC95 upper (%)':rhi,
                        'Mean Δ [95% MC CI]':f'{fmt_signed(delta)} [{fmt_signed(lo)}, {fmt_signed(hi)}]'
                    })
    result = pd.DataFrame(rows)
    if len(result) != 5*4*7*8:
        raise AssertionError('Unexpected number of comparisons.')
    return result


def write_excel(df, destination):
    wb = Workbook()
    intro = wb.active
    intro.title = 'Read me'
    notes = [
        'MAIN MODEL COMPARISON | beta = 0.10 | SIMULATION YEARS 1–8',
        'Source: supplied simulation workbook; 100 matched replicate IDs per scenario expected.',
        'Contrasts: M2–M1, M3–M1, M4–M1, M5–M1, M3–M2, M4–M3, M5–M4.',
        'Absolute difference = model mean minus reference mean, on the outcome scale.',
        'Absolute 95% MC CI: paired Student-t interval across replicate-level differences.',
        'Relative difference (%) = 100 × (model mean − reference mean) / reference mean.',
        f'Relative 95% MC CI: percentile paired bootstrap, {BOOTSTRAP_REPS} resamples.',
        'M1 none-homophily is the common baseline; duplicate M1 labels are not independent runs.',
        'Year 1 = 2012, Year 8 = 2019; no artificial Year 0 annual observation.',
        'Confidence intervals quantify Monte Carlo precision, not parameter or structural uncertainty.',
        'Prevalence is in percentage points; incidence and lambda retain their original rates.',
    ]
    for line in notes:
        intro.append([line])
    intro.column_dimensions['A'].width = 110
    intro['A1'].font = Font(size=14,bold=True,color='17365D')
    for sheet_name in list(METRICS) + ['All comparisons']:
        subset = df if sheet_name == 'All comparisons' else df[df['Outcome']==sheet_name]
        cols = (['Outcome','Unit','Beta'] if sheet_name == 'All comparisons' else []) + [
            'Homophily','Model','Reference','Simulation year','Reference mean','Model mean',
            'Relative difference (%)','Relative MC95 lower (%)','Relative MC95 upper (%)',
            'Mean Δ [95% MC CI]','N paired','Absolute paired difference',
            'Absolute MC95 lower','Absolute MC95 upper','Calendar year']
        ws = wb.create_sheet(sheet_name)
        ws.append(cols)
        for vals in subset[cols].itertuples(index=False,name=None):
            ws.append([float(x) if isinstance(x,np.floating) else x for x in vals])
        ws.freeze_panes = 'D2' if sheet_name=='All comparisons' else 'D2'
        ws.auto_filter.ref = ws.dimensions
        ws.row_dimensions[1].height = 29
        for cell in ws[1]:
            cell.fill = PatternFill('solid',fgColor='17365D')
            cell.font = Font(color='FFFFFF',bold=True)
            cell.alignment = Alignment(wrap_text=True,vertical='center')
        for j, heading in enumerate(cols,1):
            width = 37 if heading == 'Mean Δ [95% MC CI]' else min(30,max(13,len(heading)+2))
            ws.column_dimensions[get_column_letter(j)].width = width
            if heading in ('Reference mean','Model mean','Absolute paired difference',
                           'Absolute MC95 lower','Absolute MC95 upper'):
                for col_cells in ws.iter_cols(min_col=j,max_col=j,min_row=2):
                    for cell in col_cells: cell.number_format = '0.0000'
            if heading in ('Relative difference (%)','Relative MC95 lower (%)','Relative MC95 upper (%)'):
                for col_cells in ws.iter_cols(min_col=j,max_col=j,min_row=2):
                    for cell in col_cells: cell.number_format = '+0.00;-0.00;0.00'
    wb.save(destination)


def write_latex(df, path):
    # Ready for LaTeX \usepackage{booktabs,longtable}; escape text labels.
    out = ['% Requires \\usepackage{booktabs,longtable}', '% All annual results at beta=0.10.']
    for outcome in METRICS:
        sub = df[df['Outcome']==outcome]
        title = outcome.replace('&',r'\&')
        out += [r'\clearpage',r'\small',r'\begin{longtable}{lllrrrl}',
                rf'\caption{{{title}: paired model comparisons at $\beta=0.10$, Years 1--8}}\\',
                r'\toprule Homophily & Model & Reference & Year & Reference mean & Model mean & Relative $\Delta$ & Mean $\Delta$ [95\% MC CI]\\ \midrule',
                r'\endfirsthead',
                r'\toprule Homophily & Model & Reference & Year & Reference mean & Model mean & Relative $\Delta$ & Mean $\Delta$ [95\% MC CI]\\ \midrule',
                r'\endhead']
        # eight columns, so longtable needs eight column specifiers.
        out[-6] = r'\begin{longtable}{lllrrrrl}'
        for r in sub.itertuples(index=False):
            hom = getattr(r,'Homophily')
            model = getattr(r,'Model')
            reference = getattr(r,'Reference')
            year = getattr(r,'_6') if False else int(r[sub.columns.get_loc('Simulation year')])
            ref_mean = r[sub.columns.get_loc('Reference mean')]
            model_mean = r[sub.columns.get_loc('Model mean')]
            relative = r[sub.columns.get_loc('Relative difference (%)')]
            formatted = r[sub.columns.get_loc('Mean Δ [95% MC CI]')]
            out.append(f'{hom} & {model} & {reference} & {year} & {ref_mean:.4f} & {model_mean:.4f} & {relative:+.2f}\\% & {formatted}\\\\')
        out += [r'\bottomrule',r'\end{longtable}']
    path.write_text('\n'.join(out)+'\n',encoding='utf-8')


def main():
    # Jupyter kernels inject '-f <kernel.json>' into sys.argv; ignore these.
    args = sys.argv[1:]
    if len(args)>=2 and not args[0].startswith('-') and not args[1].startswith('-'):
        input_file, output_dir = Path(args[0]),Path(args[1])
    else:
        input_file, output_dir = INPUT_FILE, OUTPUT_DIR
    output_dir.mkdir(parents=True,exist_ok=True)
    data = read_source(input_file)
    results = compute(data)
    xlsx = output_dir/'HCV_beta_0_10_all_years_paired_MC95.xlsx'
    csv = output_dir/'HCV_beta_0_10_all_years_paired_MC95.csv'
    tex = output_dir/'HCV_beta_0_10_all_years_paired_tables.tex'
    write_excel(results,xlsx)
    results.to_csv(csv,index=False)
    write_latex(results,tex)
    print(f'Input: {input_file}\nBeta: {BETA}\nRows: {len(results)}')
    print(f'Excel: {xlsx}\nCSV: {csv}\nLaTeX: {tex}')

if __name__ == '__main__':
    main()


# In[8]:


#Treatment and transmission sensitivity analysis
# Dependencies: pip install pandas numpy matplotlib
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D

# EDIT THESE THREE PATHS
TRANSMISSION_CSV = Path(r'Full comparison beta sweeps.csv')
TREATMENT_CSV = Path(r'TREATMENT_SENSITIVITY.csv')
OUTPUT_DIR = Path(r'Combined_Sensitivity_Analysis Revised')

HOMOPHILY = ['none', 'low', 'medium', 'high']
HOM_LABELS = dict(zip(HOMOPHILY, ['No homophily','Low homophily','Medium homophily','High homophily']))
MODELS = ['M1','M2','M3','M4','M5']
YEARS = np.arange(1,9)
BETAS = [0.0044,0.01,0.02,0.05,0.10,0.20]
TREATMENTS = {'low': (0.025,0.05), 'main': (0.05,0.10), 'high': (0.10,0.15)}
COLORS = dict(zip(MODELS,['#162d46','#d16a38','#198579','#8056a3','#a57d22']))
STYLES = dict(zip(MODELS,['-','--','-.',':',(0,(5,1,1,1))]))
MARKERS = dict(zip(MODELS,['o','s','^','D','v']))
# Shared manuscript style (same as main comparison)
FONT_SIZE = 12
TITLE_SIZE = 13
AXIS_LABEL_SIZE = 13
TICK_LABEL_SIZE = 11
LEGEND_SIZE = 11
LINE_WIDTH = 2.0
MARKER_SIZE = 4.5
AXIS_WIDTH = 0.9
TICK_WIDTH = 0.8
TICK_LENGTH = 3.0
GRID_WIDTH = 0.6
DPI = 550
# Keep all scenarios together; compact width reduces print downscaling.
FIGURE_WIDTH = 10.0
ROW_HEIGHT = 2.05
FIGURE_EXTRA_HEIGHT = 0.9
LEFT, RIGHT, TOP, BOTTOM = .19, .98, .94, .13
WSPACE, HSPACE = .20, .30
YLABEL = 'Primary incidence\n(per 100 never-infected\nsusceptible PY)'
plt.rcParams.update({
    'font.family': 'DejaVu Sans', 'font.size': FONT_SIZE,
    'axes.titlesize': TITLE_SIZE, 'axes.labelsize': AXIS_LABEL_SIZE,
    'xtick.labelsize': TICK_LABEL_SIZE, 'ytick.labelsize': TICK_LABEL_SIZE,
    'legend.fontsize': LEGEND_SIZE, 'axes.linewidth': AXIS_WIDTH,
    'xtick.major.width': TICK_WIDTH, 'ytick.major.width': TICK_WIDTH,
    'xtick.major.size': TICK_LENGTH, 'ytick.major.size': TICK_LENGTH,
    'pdf.fonttype': 42, 'ps.fonttype': 42,
    'axes.spines.top': False, 'axes.spines.right': False,
    'savefig.facecolor': 'white', 'savefig.dpi': DPI
})


def load_behaviorspace(path):
    if not path.is_file():
        raise FileNotFoundError(f'Input file not found: {path}')
    data = pd.read_csv(path, skiprows=6, low_memory=False)
    data.columns = [str(c).strip().replace('[','').replace(']','') for c in data.columns]
    required = ['model-version','homophily-level','replicate-id','beta','step'] + [f'item {y-1} annual-primary-incidence-rate-list' for y in YEARS]
    missing = [c for c in required if c not in data]
    if missing:
        raise ValueError(f'Missing expected columns: {missing}')
    if not data['step'].eq(2912).all():
        raise ValueError('Some runs have not completed all 2,912 simulation days.')
    return data


def summarise(data, kind):
    transmission = kind == 'transmission'
    settings = BETAS if transmission else list(TREATMENTS)
    key = 'beta' if transmission else 'treatment-scenario'
    expected = 12000 if transmission else 6000
    if len(data) != expected:
        raise ValueError(f'Expected {expected} runs; found {len(data)}')
    if not transmission:
        for c in [key,'baseline-treatment','new-treatment-level']:
            if c not in data:
                raise ValueError(f'Missing {c} column')
        if not np.isclose(data['beta'],0.10).all():
            raise ValueError('Treatment data include beta values other than 0.10')
    if data.duplicated(['model-version','homophily-level',key,'replicate-id']).any():
        raise ValueError('Duplicate replicate IDs within a scenario')
    records = []
    for setting in settings:
        rows = data[np.isclose(data[key],setting)] if transmission else data[data[key]==setting]
        if not transmission:
            low,high = TREATMENTS[setting]
            if not np.isclose(rows['baseline-treatment'],low).all() or not np.isclose(rows['new-treatment-level'],high).all():
                raise ValueError(f'Unexpected treatment rates for {setting}')
        for hom in HOMOPHILY:
            for model in MODELS:
                subset = rows[(rows['homophily-level']==hom)&(rows['model-version']==model)]
                if len(subset)!=100:
                    raise ValueError(f'Expected 100 replicates for {setting}, {hom}, {model}; found {len(subset)}')
                for year in YEARS:
                    values = pd.to_numeric(subset[f'item {year-1} annual-primary-incidence-rate-list'],errors='raise')
                    records.append(dict(setting=setting,homophily=hom,model=model,year=int(year),n=len(values),mean=values.mean()))
    return pd.DataFrame(records)


def draw_panel(ax, summary, setting, hom):
    for m in MODELS:
        q = summary[(summary.setting==setting)&(summary.homophily==hom)&(summary.model==m)].sort_values('year')
        if len(q)!=8:
            raise ValueError(f'Expected 8 annual observations: {setting}, {hom}, {m}')
        ax.plot(q.year,q['mean'],color=COLORS[m],ls=STYLES[m],marker=MARKERS[m],ms=MARKER_SIZE,lw=LINE_WIDTH,label=m,zorder=3)
    ax.set_xlim(1,8)
    ax.margins(x=0)
    ax.set_xticks(YEARS)
    ax.grid(axis='y',color='#e5e5e5',lw=GRID_WIDTH)
    ax.tick_params(axis='both',labelsize=TICK_LABEL_SIZE,length=TICK_LENGTH,width=TICK_WIDTH)


def save(fig, directory, stem):
    directory.mkdir(parents=True,exist_ok=True)
    for ext in ['pdf','png']:
        path = directory / f'{stem}.{ext}'
        fig.savefig(path,bbox_inches='tight',dpi=DPI)
        print('Saved:',path)
    plt.close(fig)


def legend(fig):
    handles = [Line2D([0],[0],color=COLORS[m],ls=STYLES[m],marker=MARKERS[m],lw=LINE_WIDTH,ms=MARKER_SIZE,label=m) for m in MODELS]
    fig.legend(handles=handles,loc='lower center',bbox_to_anchor=(.55,0.10 / fig.get_figheight()),ncol=5,frameon=False,fontsize=LEGEND_SIZE)


def overview(summary, settings, labels, directory, stem):
    n = len(settings)
    fig,axes = plt.subplots(n,4,figsize=(FIGURE_WIDTH,ROW_HEIGHT*n+FIGURE_EXTRA_HEIGHT),sharex=True,sharey=True,squeeze=False)
    fig.subplots_adjust(left=LEFT,right=RIGHT,top=TOP,bottom=max(BOTTOM, 0.95 / fig.get_figheight()),hspace=HSPACE,wspace=WSPACE)
    for i,setting in enumerate(settings):
        for j,hom in enumerate(HOMOPHILY):
            ax=axes[i,j]
            draw_panel(ax,summary,setting,hom)
            if i==0:
                ax.set_title(HOM_LABELS[hom].replace(" homophily", "\nhomophily"),fontsize=TITLE_SIZE,weight='bold',pad=9)
            if j==0:
                ax.set_ylabel(labels[i],fontsize=AXIS_LABEL_SIZE,weight='bold',labelpad=10)
    fig.supylabel(YLABEL,x=.012,fontsize=AXIS_LABEL_SIZE)
    fig.supxlabel('Simulation year',y=0.48 / fig.get_figheight(),fontsize=AXIS_LABEL_SIZE)
    legend(fig)
    save(fig,directory,stem)


def main():
    for kind,path,settings,labels,shape in [
        ('transmission',TRANSMISSION_CSV,BETAS,[f'β = {b:g}' for b in BETAS],'6x4'),
        ('treatment',TREATMENT_CSV,list(TREATMENTS),[f'{s.title()}:\n{a:g} → {b:g}' for s,(a,b) in TREATMENTS.items()],'3x4')]:
        summary=summarise(load_behaviorspace(path),kind)
        directory=OUTPUT_DIR/kind
        directory.mkdir(parents=True,exist_ok=True)
        summary.to_csv(directory/f'{kind}_primary_incidence_annual_means.csv',index=False)
        prefix=f'{kind}_sensitivity_primary_incidence'
        overview(summary,settings,labels,directory,f'{prefix}_{shape}')

if __name__=='__main__':
    main()


# In[9]:


# Correlated sharing sensitivity analysis
# Dependencies: pip install pandas numpy matplotlib
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

INPUT = Path(r"CORRELATED_SHARING_EXPERIMENT.csv")
OUT = Path(r'correlated_sharing_three_figures Revised')

# Shared manuscript specifications (points, except figure dimensions in inches).
FONT_SIZE = 12
TITLE_SIZE = 13
AXIS_LABEL_SIZE = 13
TICK_LABEL_SIZE = 11
LEGEND_SIZE = 11
LINE_WIDTH = 2.0
MARKER_SIZE = 4.5
AXIS_WIDTH = 0.9
TICK_WIDTH = 0.8
TICK_LENGTH = 3.0
GRID_WIDTH = 0.6
DPI = 550
FIGURE_WIDTH = 10.0
ROW_HEIGHT = 2.05
FIGURE_EXTRA_HEIGHT = 0.9
FIGURE_HEIGHT = 2 * ROW_HEIGHT + FIGURE_EXTRA_HEIGHT
WSPACE = 0.20
HSPACE = 0.30
plt.rcParams.update({
    'font.family': 'DejaVu Sans', 'font.size': FONT_SIZE,
    'axes.titlesize': TITLE_SIZE, 'axes.labelsize': AXIS_LABEL_SIZE,
    'xtick.labelsize': TICK_LABEL_SIZE, 'ytick.labelsize': TICK_LABEL_SIZE,
    'legend.fontsize': LEGEND_SIZE, 'axes.linewidth': AXIS_WIDTH,
    'xtick.major.width': TICK_WIDTH, 'ytick.major.width': TICK_WIDTH,
    'xtick.major.size': TICK_LENGTH, 'ytick.major.size': TICK_LENGTH,
    'pdf.fonttype': 42, 'ps.fonttype': 42, 'savefig.dpi': DPI,
    'axes.spines.top': False, 'axes.spines.right': False,
    'savefig.facecolor': 'white',
})
models = ['M4', 'M5']
homs = ['none', 'low', 'medium', 'high']
hom_labels = dict(zip(homs, ['No\nhomophily', 'Low\nhomophily', 'Medium\nhomophily', 'High\nhomophily']))
years = np.arange(2012, 2020)
metrics = [
    ('annual-prevalence-rate', 100., 'HCV prevalence (%)', 'prevalence'),
    ('annual-primary-incidence-rate-list', 1., 'Primary incidence\n(per 100 never-infected\nsusceptible PY)', 'primary_incidence'),
    ('annual-new-infections-list', 1., 'New infection episodes\n(annual count)', 'all_new_infections'),
]

def parse_array(s):
    a = np.fromstring(str(s).strip('[]'), sep=' ')
    if a.size != 8:
        raise ValueError(f'Expected eight annual values: {s}')
    return a

def make_figures(summary):
    for col, factor, ylabel, slug in metrics:
        fig, axes = plt.subplots(2, 4, figsize=(FIGURE_WIDTH, FIGURE_HEIGHT), sharex=True, sharey=True)
        subset = summary[summary.metric == slug]
        for i, model in enumerate(models):
            for j, hom in enumerate(homs):
                ax = axes[i, j]
                for correlated, style, color, label in [(False, '-', '#2878a9', 'Original'), (True, '--', '#e5822a', 'Correlated receptive-distributive sharing')]:
                    z = subset[(subset.model == model) & (subset.homophily == hom) & (subset.correlated == correlated)].sort_values('year')
                    ax.plot(z.year - 2011, z['mean'], style, color=color, marker='o', ms=MARKER_SIZE, lw=LINE_WIDTH, label=label, zorder=3)
                ax.set_xticks(np.arange(1, 9))
                ax.set_xlim(1, 8)
                ax.margins(x=0)
                ax.set_ylim(bottom=0)
                ax.grid(axis='y', color='#e5e5e5', lw=GRID_WIDTH)
                ax.tick_params(axis='both', labelsize=TICK_LABEL_SIZE, width=TICK_WIDTH, length=TICK_LENGTH)
                if j == 0:
                    ax.set_ylabel(model, fontsize=AXIS_LABEL_SIZE, fontweight='bold', rotation=90, labelpad=8)
                if i == 0:
                    ax.set_title(hom_labels[hom], fontsize=TITLE_SIZE, weight='bold', pad=9)
        fig.supylabel(ylabel, x=.012, fontsize=AXIS_LABEL_SIZE)
        fig.supxlabel('Simulation year', y=.09, fontsize=AXIS_LABEL_SIZE)
        handles, labels = axes[0, 0].get_legend_handles_labels()
        fig.legend(handles, labels, loc='lower center', ncol=2, frameon=False, bbox_to_anchor=(.55, .015), fontsize=LEGEND_SIZE)
        fig.subplots_adjust(left=.18, right=.985, top=.88, bottom=.19, hspace=HSPACE, wspace=WSPACE)
        for ext in ['png', 'pdf']:
            fig.savefig(OUT / f'correlated_vs_original_{slug}_beta_0_10.{ext}', dpi=DPI, bbox_inches='tight')
        plt.close(fig)

def main():
    OUT.mkdir(parents=True, exist_ok=True)
    with INPUT.open(encoding='utf-8-sig') as f:
        lines = [next(f) for _ in range(12)]
    header_idx = next((i for i, line in enumerate(lines) if '"replicate-id"' in line and '"model-version"' in line), None)
    if header_idx is None:
        raise ValueError('Could not locate BehaviorSpace column header in first 12 lines')
    df = pd.read_csv(INPUT, skiprows=header_idx, low_memory=False)
    df = df[np.isclose(pd.to_numeric(df['beta'], errors='coerce'), 0.10)].copy()
    df['correlated-sharing?'] = df['correlated-sharing?'].astype(str).str.lower().eq('true')
    df['replicate-id'] = pd.to_numeric(df['replicate-id'], errors='raise').astype(int)
    expected = pd.MultiIndex.from_product([models, homs, [False, True]], names=['model-version', 'homophily-level', 'correlated-sharing?'])
    counts = df.groupby(list(expected.names)).size().reindex(expected, fill_value=0)
    if not counts.eq(100).all():
        raise ValueError(f'Expected 100 replications per condition:\n{counts.to_string()}')
    records = []
    for col, factor, ylabel, slug in metrics:
        for model in models:
            for hom in homs:
                for correlated in [False, True]:
                    z = df[(df['model-version'] == model) & (df['homophily-level'] == hom) & (df['correlated-sharing?'] == correlated)].sort_values('replicate-id')
                    if z['replicate-id'].duplicated().any():
                        raise ValueError(f'Duplicate replicate IDs: {model}, {hom}, {correlated}')
                    mat = np.stack(z[col].map(parse_array).to_list()) * factor
                    for year, mean in zip(years, mat.mean(axis=0)):
                        records.append(dict(metric=slug, model=model, homophily=hom, correlated=correlated, year=int(year), mean=float(mean), n=len(z)))
    summary = pd.DataFrame(records)
    summary.to_csv(OUT / 'annual_sensitivity_means_beta_0_10.csv', index=False)
    make_figures(summary)
    paired = []
    for col, factor, ylabel, slug in metrics:
        for model in models:
            for hom in homs:
                z = df[(df['model-version'] == model) & (df['homophily-level'] == hom)]
                original = z[z['correlated-sharing?'] == False].set_index('replicate-id')
                correlated = z[z['correlated-sharing?'] == True].set_index('replicate-id')
                ids = original.index.intersection(correlated.index).sort_values()
                if len(ids) != 100:
                    raise ValueError(f'Expected 100 matched replicate IDs: {model}, {hom}')
                a = np.stack(original.loc[ids, col].map(parse_array).to_list()) * factor
                b = np.stack(correlated.loc[ids, col].map(parse_array).to_list()) * factor
                delta = b - a
                for k, year in enumerate(years):
                    original_mean = float(a[:, k].mean())
                    paired.append(dict(metric=slug, model=model, homophily=hom, year=int(year), original_mean=original_mean,
                                       correlated_mean=float(b[:, k].mean()), mean_paired_difference=float(delta[:, k].mean()),
                                       relative_difference_pct=float(100 * delta[:, k].mean() / original_mean) if original_mean != 0 else np.nan,
                                       n_pairs=len(ids)))
    paired_df = pd.DataFrame(paired)
    paired_df.to_csv(OUT / 'annual_paired_sensitivity_differences_beta_0_10.csv', index=False)
    paired_df[paired_df.year == 2019].to_csv(OUT / 'year8_paired_sensitivity_differences_beta_0_10.csv', index=False)
    print('Saved figures and CSV summaries in', OUT)

if __name__ == '__main__':
    main()


# In[ ]:


#top 20% exposure analysis (first split the output dataset)

"""Split a final-step BehaviorSpace table into the two exposure-rank analysis inputs."""

import argparse
import csv
from pathlib import Path
import pandas as pd


# Mapping of analysis column names to BehaviorSpace reporters
FIELDS = {
    'Model': 'model-version',
    'Homophily': 'homophily-level',
    'Replicate': 'replicate-id',
    'Run number': '[run number]',
    'Random seed': 'run-seed',
    'Core population fraction': 'mechanism-core-population-fraction',
    'Top 20% core agent fraction': 'mechanism-top20-core-fraction',
    'Top 20% core enrichment': 'mechanism-top20-core-enrichment',
    'Top 20% receptions to core fraction': 'mechanism-top20-core-exposure-fraction',
    'Top 20% receptions while infected fraction': 'mechanism-top20-while-infected-fraction',
    'Top 20% receptions while nonsusceptible fraction': 'mechanism-top20-while-nonsusceptible-fraction',
    'Top 20% core receptions while infected fraction': 'mechanism-top20-core-while-infected-fraction',
    'Top 20% receptions to infected core joint fraction': 'mechanism-top20-core-infected-joint-reception-fraction',
    'Top 20% agents infected at end fraction': 'mechanism-top20-end-infected-fraction',
    'Beta': 'beta',
    'Staggered initialisation': 'initial-stagger?',
    'Final tick': '[step]',
    'Initial infected': 'initial-infected',
    'Population size': 'pop-size',
    'Base sharing probability': 'p-share',
    'Lambda s': 'lambda-s',
    'Lambda x': 'lambda-x',
    'Duration lambda': 'duration-lambda',
    'Duration min years': 'duration-min-years',
    'Duration max years': 'duration-max-years',
    'Degree scenario': 'degree_scenario',
    'Baseline treatment': 'baseline-treatment',
    'New treatment level': 'new-treatment-level',
    'Debug mode': 'debug-mode?',
}


def split_table(source, out):

    # Check that the input file exists
    if not source.is_file():
        raise FileNotFoundError(f'Input file not found: {source}')

    # Locate the BehaviorSpace table header
    with source.open(encoding='utf-8-sig', newline='') as f:
        for i, row in enumerate(csv.reader(f)):
            if row and row[0] == '[run number]':
                break
        else:
            raise ValueError('BehaviorSpace table header not found')

    # Import the original BehaviorSpace output
    raw = pd.read_csv(
        source,
        skiprows=i,
        keep_default_na=False
    )

    # Check that all required columns are present
    required = set(FIELDS.values()) | {
        'mechanism-top20-agent-rows'
    }

    missing = required - set(raw.columns)

    if missing:
        raise ValueError(f'Missing columns: {sorted(missing)}')

    # Extract and rename the run-level summary columns
    summary = raw[list(FIELDS.values())].rename(
        columns={v: k for k, v in FIELDS.items()}
    )

    keys = ['Model', 'Homophily', 'Replicate']

    # Verify one final-step record per configuration and replicate
    if (
        summary.duplicated(keys).any()
        or not summary['Final tick'].eq(2912).all()
    ):
        raise ValueError(
            'Expected one final-step record per configuration and replicate'
        )

    # Check consistency between replicate parameter and reporter
    if 'replicate-id.1' in raw.columns:
        if not raw['replicate-id'].eq(raw['replicate-id.1']).all():
            raise ValueError(
                'Replicate parameter and reporter disagree'
            )

    # Verify the random-seed allocation
    if not summary['Random seed'].eq(
        1000000 + summary['Replicate']
    ).all():
        raise ValueError('Unexpected random seeds')

    # Verify all 600 planned simulation runs
    expected = {
        (m, h, r)
        for m in ['M3', 'M4', 'M5']
        for h in ['none', 'high']
        for r in range(1, 101)
    }

    observed = set(
        summary[keys].itertuples(index=False, name=None)
    )

    if observed != expected:
        raise ValueError('Expected all 600 planned runs')

    # Extract the individual top-20% agent records
    agents = summary[keys + ['Run number']].copy()

    agents['Agent records (NetLogo list)'] = (
        raw['mechanism-top20-agent-rows']
    )

    # Check for empty agent records
    if agents['Agent records (NetLogo list)'].str.strip().isin(
        ['', '[]']
    ).any():
        raise ValueError('Empty agent records')

    # Sort both datasets consistently
    order = summary.sort_values(keys).index

    # Create the output directory
    out.mkdir(parents=True, exist_ok=True)

    # Define the two output files
    summary_file = out / 'HCV_top20_reformatted.csv'
    agent_file = out / 'HCV_top20_agent_records.csv'

    # Export the run-level summary dataset
    summary.loc[order].to_csv(
        summary_file,
        index=False
    )

    # Export the individual agent records dataset
    agents.loc[order].to_csv(
        agent_file,
        index=False
    )

    # Report successful completion
    print('\nData processing completed successfully.')
    print(f'Number of simulation runs: {len(summary)}')
    print(f'\nInput file:\n{source}')
    print(f'\nSummary output:\n{summary_file}')
    print(f'\nAgent records output:\n{agent_file}')


if __name__ == '__main__':

    parser = argparse.ArgumentParser(description=__doc__)

    # Input BehaviorSpace CSV file
    parser.add_argument(
        'source',
        nargs='?',
        type=Path,
        default=Path(
            r"main top_rank_20%_core_exposure.csv"
        ),
        help='BehaviorSpace table CSV'
    )

    # Output directory
    parser.add_argument(
        '--out',
        type=Path,
        default=Path(
            r"HCV_top20_reformatted_data"
        ),
        help='Directory for reformatted CSV files'
    )

    args = parser.parse_args()

    split_table(args.source, args.out)


# In[10]:


#Analyse NetLogo top-20% infectious-source reception mechanism diagnostics.

from __future__ import annotations
import argparse
import re
import warnings
from pathlib import Path
import numpy as np
import pandas as pd
from scipy import stats
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

# Shared manuscript figure specifications
FONT_SIZE = 12
TITLE_SIZE = 13
AXIS_LABEL_SIZE = 13
TICK_LABEL_SIZE = 11
LEGEND_SIZE = 11
LINE_WIDTH = 2.0
MARKER_SIZE = 4.5
AXIS_WIDTH = 0.9
TICK_WIDTH = 0.8
TICK_LENGTH = 3.0
GRID_WIDTH = 0.6
DPI = 550
SUMMARY_SIZE = (10.0, 6.8)
CONTRAST_SIZE = (8.0, 6.8)
plt.rcParams.update({'font.family': 'DejaVu Sans', 'font.size': FONT_SIZE,
    'axes.titlesize': TITLE_SIZE, 'axes.labelsize': AXIS_LABEL_SIZE,
    'xtick.labelsize': TICK_LABEL_SIZE, 'ytick.labelsize': TICK_LABEL_SIZE,
    'legend.fontsize': LEGEND_SIZE, 'axes.linewidth': AXIS_WIDTH,
    'xtick.major.width': TICK_WIDTH, 'ytick.major.width': TICK_WIDTH,
    'xtick.major.size': TICK_LENGTH, 'ytick.major.size': TICK_LENGTH,
    'pdf.fonttype': 42, 'ps.fonttype': 42, 'savefig.dpi': DPI,
    'axes.spines.top': False, 'axes.spines.right': False,
    'savefig.facecolor': 'white'})

from textwrap import fill

def save_figure(fig, out, stem):
    for ext in ('png', 'pdf'):
        fig.savefig(out / f'{stem}.{ext}', dpi=DPI, bbox_inches='tight')
    plt.close(fig)


METRICS = {
 'Core population fraction': 'Core population share',
 'Top 20% core agent fraction': 'Core share of top-exposed agents',
 'Top 20% core enrichment': 'Core enrichment ratio',
 'Top 20% receptions to core fraction': 'Top-20% receptions to core',
 'Top 20% receptions while infected fraction': 'Top-20% receptions while infected',
 'Top 20% receptions while nonsusceptible fraction': 'Top-20% receptions while nonsusceptible',
 'Top 20% core receptions while infected fraction': 'Infected share of top-20% core receptions',
 'Top 20% receptions to infected core joint fraction': 'Top-20% receptions to infected core',
 'Top 20% agents infected at end fraction': 'Top-exposed agents infected at end',
}
PRIMARY = 'Top 20% receptions to infected core joint fraction'
KEY = ['Model', 'Homophily', 'Replicate']
GROUPS = ['M3', 'M4', 'M5']
CONDITIONS = ['none', 'high']


def interval(x, confidence=0.95):
    a = np.asarray(x, dtype=float)
    a = a[np.isfinite(a)]
    if len(a) == 0:
        return np.nan, np.nan, np.nan, 0
    mean = float(np.mean(a))
    if len(a) == 1:
        return mean, np.nan, np.nan, 1
    se = stats.sem(a)
    half = float(stats.t.ppf((1 + confidence) / 2, len(a) - 1) * se)
    return mean, mean - half, mean + half, len(a)


def holm_adjust(pvals):
    a = np.asarray(pvals, dtype=float)
    out = np.full(len(a), np.nan)
    valid = np.where(np.isfinite(a))[0]
    order = valid[np.argsort(a[valid])]
    running = 0.0
    for rank, idx in enumerate(order):
        running = max(running, min(1.0, a[idx] * (len(order) - rank)))
        out[idx] = running
    return out


def validate(df):
    needed = set(KEY + list(METRICS))
    missing = sorted(needed - set(df.columns))
    if missing:
        raise ValueError(f'Missing columns: {missing}')
    df = df.copy()
    df['Model'] = df['Model'].astype(str).str.strip().str.upper()
    df['Homophily'] = df['Homophily'].astype(str).str.strip().str.lower()
    df['Replicate'] = pd.to_numeric(df['Replicate'], errors='raise').astype(int)
    for m in METRICS:
        df[m] = pd.to_numeric(df[m], errors='coerce')
    if df.duplicated(KEY).any():
        raise ValueError('Duplicate Model/Homophily/Replicate rows found')
    unexpected = df.loc[~df['Model'].isin(GROUPS) | ~df['Homophily'].isin(CONDITIONS), KEY]
    if len(unexpected):
        raise ValueError(f'Unexpected configurations:\n{unexpected.head()}')
    for m in METRICS:
        if m == 'Top 20% core enrichment':
            bad = df[m].notna() & (df[m] < 0)
        else:
            bad = df[m].notna() & ~df[m].between(0, 1)
        if bad.any():
            raise ValueError(f'Invalid values in {m}: {bad.sum()}')
    checks = []
    for (model, hom), g in df.groupby(['Model', 'Homophily']):
        checks.append({'Model': model, 'Homophily': hom, 'Runs': len(g),
                       'Replicate IDs unique': g['Replicate'].nunique() == len(g),
                       'Missing numeric cells': int(g[list(METRICS)].isna().sum().sum())})
        if len(g) != 100:
            warnings.warn(f'{model}/{hom}: {len(g)} runs, not the planned 100')
    calc = df['Top 20% core agent fraction'] / df['Core population fraction'].replace(0, np.nan)
    enrichment_error = np.abs(calc - df['Top 20% core enrichment'])
    checks.append({'Model': 'ALL', 'Homophily': 'enrichment check', 'Runs': len(df),
                   'Replicate IDs unique': True,
                   'Missing numeric cells': int((enrichment_error > 1e-8).sum())})
    if (enrichment_error > 1e-8).any():
        warnings.warn('Core enrichment differs from core fraction / population fraction')
    joint = df['Top 20% receptions to infected core joint fraction']
    if ((joint - df['Top 20% receptions to core fraction']) > 1e-8).any() or        ((joint - df['Top 20% receptions while infected fraction']) > 1e-8).any():
        warnings.warn('Joint fraction exceeds one of its marginal fractions; inspect reporters')
    for c in ['Beta', 'Staggered initialisation', 'Final tick']:
        if c in df and df[c].nunique(dropna=False) != 1:
            warnings.warn(f'{c} varies across runs; stratification may be necessary')
    return df, pd.DataFrame(checks)


def summaries(df):
    rows = []
    for (model, hom), g in df.groupby(['Model', 'Homophily'], sort=True):
        for metric in METRICS:
            mean, lo, hi, n = interval(g[metric])
            rows.append({'Model': model, 'Homophily': hom, 'Metric': metric,
                         'Label': METRICS[metric], 'N': n, 'Mean': mean,
                         'SD': g[metric].std(ddof=1), 'CI95 lower': lo,
                         'CI95 upper': hi, 'Median': g[metric].median(),
                         'Q25': g[metric].quantile(.25), 'Q75': g[metric].quantile(.75)})
    return pd.DataFrame(rows)


def comparisons(df):
    rows = []
    for model in GROUPS:
        g = df[df['Model'] == model]
        no = g[g['Homophily'] == 'none'].set_index('Replicate')
        hi = g[g['Homophily'] == 'high'].set_index('Replicate')
        shared = no.index.intersection(hi.index)
        for metric in METRICS:
            pairs = pd.DataFrame({'none': no.loc[shared, metric],
                                  'high': hi.loc[shared, metric]}).dropna()
            diffs = pairs['high'] - pairs['none']
            mean, lo, up, n = interval(diffs)
            if n > 1 and np.std(diffs, ddof=1) > 0:
                p = float(stats.ttest_1samp(diffs, 0).pvalue)
            elif n > 1:
                p = 1.0 if np.allclose(diffs, 0) else 0.0
            else:
                p = np.nan
            rows.append({'Model': model, 'Metric': metric, 'Label': METRICS[metric],
                         'N paired': n, 'Mean none': pairs['none'].mean(),
                         'Mean high': pairs['high'].mean(),
                         'Mean difference (high - none)': mean,
                         'Difference CI95 lower': lo, 'Difference CI95 upper': up,
                         'Paired t-test p (exploratory)': p,
                         'Positive differences': int((diffs > 0).sum()),
                         'Negative differences': int((diffs < 0).sum()),
                         'Zero differences': int((diffs == 0).sum())})
    out = pd.DataFrame(rows)
    # Multiplicity adjustment within the three pre-specified primary contrasts.
    mask = out['Metric'].eq(PRIMARY)
    out['Primary Holm-adjusted p'] = np.nan
    out.loc[mask, 'Primary Holm-adjusted p'] = holm_adjust(
        out.loc[mask, 'Paired t-test p (exploratory)'].to_numpy())
    return out


def plot_metrics(summ, out):
    chosen = [PRIMARY, 'Top 20% core enrichment',
              'Top 20% core agent fraction',
              'Top 20% receptions while infected fraction',
              'Top 20% receptions to core fraction',
              'Top 20% core receptions while infected fraction']
    fig, axes = plt.subplots(2, 3, figsize=SUMMARY_SIZE)
    fig.subplots_adjust(left=.09, right=.98, top=.88, bottom=.13, wspace=.38, hspace=.65)
    for ax, metric in zip(axes.flat, chosen):
        g = summ[summ['Metric'] == metric]
        x = np.arange(len(GROUPS))
        for offset, hom, color in [(-.17, 'none', '#386cb0'), (.17, 'high', '#e08214')]:
            z = g[g['Homophily'] == hom].set_index('Model').reindex(GROUPS)
            means = z['Mean'].to_numpy(dtype=float)
            lower = means - z['CI95 lower'].to_numpy(dtype=float)
            upper = z['CI95 upper'].to_numpy(dtype=float) - means
            ax.bar(x + offset, means, width=.32, color=color, label='No homophily' if hom == 'none' else 'High homophily')
            ax.errorbar(x + offset, means, yerr=[lower, upper], fmt='none',
                        ecolor='black', capsize=3, elinewidth=LINE_WIDTH, capthick=LINE_WIDTH)
        ax.set_xticks(x, GROUPS)
        ax.set_title(fill(METRICS[metric], width=26), fontsize=TITLE_SIZE, weight='bold', pad=9)
        ax.set_ylabel('Ratio' if metric == 'Top 20% core enrichment' else 'Fraction')
        ax.grid(axis='y', color='#e5e5e5', lw=GRID_WIDTH)
        ax.set_axisbelow(True)
    handles, labels = axes.flat[0].get_legend_handles_labels()
    fig.legend(handles, labels, loc='lower center', bbox_to_anchor=(.5,.015), ncol=2, frameon=False)
    #fig.suptitle('Top-20% exposure mechanism diagnostics: mean and 95% t CI', fontsize=14)
    save_figure(fig, out, '01_mechanism_summary')


def plot_differences(comp, out):
    chosen = [PRIMARY, 'Top 20% core enrichment',
              'Top 20% core agent fraction',
              'Top 20% receptions while infected fraction']
    fig, axes = plt.subplots(2, 2, figsize=CONTRAST_SIZE)
    fig.subplots_adjust(left=.12, right=.97, top=.84, bottom=.12, wspace=.32, hspace=.65)
    for ax, metric in zip(axes.flat, chosen):
        g = comp[comp['Metric'] == metric].set_index('Model').reindex(GROUPS)
        y = np.arange(3)
        means = g['Mean difference (high - none)'].to_numpy(float)
        left = means - g['Difference CI95 lower'].to_numpy(float)
        right = g['Difference CI95 upper'].to_numpy(float) - means
        ax.errorbar(means, y, xerr=[left, right], fmt='o', color='#386cb0', capsize=4, markersize=MARKER_SIZE, elinewidth=LINE_WIDTH, capthick=LINE_WIDTH)
        ax.axvline(0, ls='--', color='gray', lw=.9)
        ax.set_yticks(y, GROUPS)
        ax.invert_yaxis()
        ax.set_title(fill(METRICS[metric], width=26), fontsize=TITLE_SIZE, weight='bold', pad=9)
        ax.set_xlabel('High − No homophily\n(ratio units)' if metric == 'Top 20% core enrichment'
                      else 'High − No homophily\n(fraction units)')
        ax.grid(axis='x', color='#e5e5e5', lw=GRID_WIDTH)
    fig.suptitle('Within-model homophily contrasts\nPaired mean differences and 95% CIs', fontsize=TITLE_SIZE, weight='bold', y=.98)
    save_figure(fig, out, '02_high_minus_none')

# Each bracketed record has seven tokens: group, total, infected, nonsusceptible,
# infected_at_end, degree, who. Parse the *actual* NetLogo list rather than eval.
RECORD = re.compile(r'\[\s*(outer|inner|core)\s+(\d+)\s+(\d+)\s+(\d+)\s+(true|false)\s+(\d+)\s+(\d+)\s*\]', re.I)

def parse_agents(path, summary, out):
    raw = pd.read_csv(path)
    needed = KEY + ['Agent records (NetLogo list)']
    if not set(needed).issubset(raw.columns):
        raise ValueError('Agent CSV lacks required fields: ' + str(set(needed)-set(raw.columns)))
    records, qc = [], []
    for row in raw.itertuples(index=False):
        d = row._asdict() if hasattr(row, '_asdict') else {}
        # positional indexing avoids namedtuple renaming of spaced columns
        model, hom, rep = str(row[0]).strip().upper(), str(row[1]).strip().lower(), int(row[2])
        blob = str(row[4])
        matches = RECORD.findall(blob)
        if not matches:
            raise ValueError(f'Could not parse agent records for {model}/{hom}/{rep}')
        for rank, (group, total, infected, nonsus, end, degree, who) in enumerate(matches, 1):
            records.append({'Model': model, 'Homophily': hom, 'Replicate': rep,
                            'Top-exposure rank (descending)': rank,
                            'Group': group.lower(), 'Receptions': int(total),
                            'Receptions while infected': int(infected),
                            'Receptions while nonsusceptible': int(nonsus),
                            'Infected at end': end.lower() == 'true',
                            'Degree': int(degree), 'Agent ID': int(who)})
        qc.append({'Model': model, 'Homophily': hom, 'Replicate': rep,
                   'Top-agent records': len(matches)})
    agents = pd.DataFrame(records)
    agents.to_csv(out / 'agent_level_top20_expanded.csv', index=False)
    qc = pd.DataFrame(qc)
    if agents.duplicated(KEY + ['Agent ID']).any():
        warnings.warn('Duplicate agent IDs within a run')
    if (agents['Receptions while infected'] > agents['Receptions']).any():
        warnings.warn('Infected reception count exceeds total in agent records')
    if (agents['Receptions while nonsusceptible'] > agents['Receptions']).any():
        warnings.warn('Nonsusceptible reception count exceeds total in agent records')
    if (agents['Receptions while infected'] > agents['Receptions while nonsusceptible']).any():
        warnings.warn('Infected receptions exceed nonsusceptible receptions in agent records')
    grouped = []
    for key, g in agents.groupby(KEY):
        denom = g['Receptions'].sum()
        core = g['Group'].eq('core')
        row = dict(zip(KEY, key))
        row.update({'Agent records': len(g),
                    'Reconstructed core agent fraction': core.mean(),
                    'Reconstructed core reception fraction':
                       g.loc[core, 'Receptions'].sum() / denom if denom else np.nan,
                    'Reconstructed infected reception fraction':
                       g['Receptions while infected'].sum() / denom if denom else np.nan,
                    'Reconstructed infected core joint fraction':
                       g.loc[core, 'Receptions while infected'].sum() / denom if denom else np.nan,
                    'Reconstructed infected-at-end agent fraction': g['Infected at end'].mean()})
        grouped.append(row)
    recon = pd.DataFrame(grouped)
    joined = summary.merge(recon, on=KEY, how='left', validate='one_to_one')
    pairs = [
        ('Top 20% core agent fraction', 'Reconstructed core agent fraction'),
        ('Top 20% receptions to core fraction', 'Reconstructed core reception fraction'),
        ('Top 20% receptions while infected fraction', 'Reconstructed infected reception fraction'),
        (PRIMARY, 'Reconstructed infected core joint fraction'),
        ('Top 20% agents infected at end fraction', 'Reconstructed infected-at-end agent fraction'),
    ]
    for reported, reconstructed in pairs:
        joined[f'Absolute error: {reported}'] = (joined[reported] - joined[reconstructed]).abs()
        nbad = int((joined[f'Absolute error: {reported}'] > 1e-8).sum())
        if nbad:
            warnings.warn(f'{nbad} runs disagree on {reported} versus reconstructed agent records')
    joined.to_csv(out / '03_agent_reporter_reconciliation.csv', index=False)
    # Agent composition in the top-exposed set, pooled as run-level averages.
    byrun = (agents.groupby(KEY + ['Group']).size().rename('Count').reset_index())
    byrun['Share'] = byrun['Count'] / byrun.groupby(KEY)['Count'].transform('sum')
    byrun.groupby(['Model','Homophily','Group'])['Share'].agg(['mean','std','count']).reset_index().to_csv(
        out / '04_top20_group_composition.csv', index=False)
    # Note: only top-20% agent records are present; cannot reconstruct full-population rankings.
    return agents, recon


def write_readme(out, df, comparisons, agents_present):
    lines = [
        '# HCV top-20% exposure mechanism: analysis notes', '',
        f'Input contains {len(df)} run-level records.',
        'M1 is excluded: it has no homophily and no comparable outer/inner/core grouping.',
        'M3: degree heterogeneity + homophily, uniform sharing probability.',
        'M4: M3 plus group-level syringe-sharing probability heterogeneity.',
        'M5: individual-level sharing probability heterogeneity.', '',
        '## Primary hypothesis',
        'Does high homophily increase the fraction of top-exposed agents\' infectious-source receptions',
        'that occur in core agents while they are already infected?',
        'Primary reporter: ' + PRIMARY, '',
        '## Comparisons',
        'High minus none is calculated *within each model* using matched replicate IDs.',
        'A paired t confidence interval/test is reported for the mean within-replicate difference.',
        'Matched seeds make a paired comparison convenient but do not guarantee identical',
        'random-number consumption or a strict common-random-numbers experimental design.',
        'Exploratory p values are not proof of a causal biological mechanism.',
        'Holm adjustment is applied to the three primary model-specific tests only.',
        'Other metrics and p values are descriptive/exploratory; avoid uncorrected multiple-testing claims.', '',
        '## Interpretation cautions',
        'Core enrichment = (core fraction among top-exposed agents) / (core population fraction).',
        'Joint infected-core fraction is weighted by receptions, not by number of agents.',
        'Infected at end is distinct from infected at time of reception.',
        'Nonsusceptible is not necessarily the same as actively infected.',
        'All reception measures are cumulative across the run, not annual rates.',
        'These are receptions from infectious sources, not transmission events.',
        'The top 20% are selected by cumulative receptions within each run.',
        'Results at beta=0.10 do not establish robustness across the six-beta grid.',
        'Homophily contrasts are within-model; across-model differences also reflect sharing heterogeneity.',
        'The top-20% joint fraction alone cannot establish the proportion of all population receptions',
        'going to infected core agents; the denominator is only receptions to top-exposed agents.',
        'High core concentration may reflect degree and sharing opportunities; this diagnostic is',
        'mechanistic supporting evidence, not definitive causal mediation.', '',
        '## Outputs',
        '00_data_quality_checks.csv: completeness and enrichment consistency.',
        '01_group_summaries.csv: per-setting run-level means and 95% confidence intervals.',
        '02_within_model_contrasts.csv: paired high-minus-none comparisons.',
        '01_mechanism_summary.png / .pdf: six panel summary.',
        '02_high_minus_none.png / .pdf: effect-size plots.',
    ]
    if agents_present:
        lines += ['agent_level_top20_expanded.csv: parsed agent records.',
                  '03_agent_reporter_reconciliation.csv: check reported metrics against agent records.',
                  '04_top20_group_composition.csv: outer/inner/core makeup of top-exposed agents.']
    lines += ['', '## Primary comparisons (high minus none)', '']
    sub = comparisons[comparisons['Metric'].eq(PRIMARY)]
    for _, r in sub.iterrows():
        lines.append(f"{r['Model']}: {r['Mean difference (high - none)']:+.5f} "
                     f"(95% CI {r['Difference CI95 lower']:+.5f} to {r['Difference CI95 upper']:+.5f})")
    lines += ['', 'See 02_within_model_contrasts.csv for numerical results.', '']
    (out / 'README_interpretation.md').write_text('\n'.join(lines), encoding='utf-8')


def main():
    p = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter
    )

    p.add_argument(
        '--summary',
        default=r"HCV_top20_reformatted.csv"
    )

    p.add_argument(
        '--agents',
        default=r"HCV_top20_agent_records.csv"
    )

    p.add_argument(
        '--out',
        default=r"HCV_top20_analysis Revised"
    )

    args = p.parse_args(args=[])

    out = Path(args.out)
    args = p.parse_args(args=[])
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    df, qc = validate(pd.read_csv(args.summary))
    qc.to_csv(out / '00_data_quality_checks.csv', index=False)
    summ = summaries(df)
    summ.to_csv(out / '01_group_summaries.csv', index=False)
    comp = comparisons(df)
    comp.to_csv(out / '02_within_model_contrasts.csv', index=False)
    plot_metrics(summ, out)
    plot_differences(comp, out)
    agent_path = Path(args.agents)
    if agent_path.exists():
        parse_agents(agent_path, df, out)
    else:
        warnings.warn(f'Agent file not found ({agent_path}); skipping agent-level checks')
    write_readme(out, df, comp, agent_path.exists())
    print('\nPrimary outcome: high minus no homophily (within model)')
    cols = ['Model', 'N paired', 'Mean none', 'Mean high',
            'Mean difference (high - none)', 'Difference CI95 lower',
            'Difference CI95 upper', 'Primary Holm-adjusted p']
    print(comp.loc[comp['Metric'].eq(PRIMARY), cols].to_string(index=False, float_format=lambda x: f'{x:.5f}'))
    print(f'\nSaved results to: {out.resolve()}')

if __name__ == '__main__':
    main()


# In[12]:


# Determination of run stability


from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from scipy.stats import t

# =====================================================
# 1. INPUT AND OUTPUT
# =====================================================

INPUT = Path(
    r"run_stability_reformatted.xlsx"
)

OUT = INPUT.parent / "Run_Stability_Final Revised"
OUT.mkdir(parents=True, exist_ok=True)

df = pd.read_excel(INPUT)

df = df.sort_values("replicate_id").reset_index(drop=True)

# Verify simulation runs
assert len(df) == 1000, "Expected 1,000 simulation runs."

assert df["replicate_id"].nunique() == 1000, (
    "Expected 1,000 unique replicate IDs."
)

if "run_seed" in df.columns:
    assert df["run_seed"].nunique() == 1000

# Required outcome columns
required_columns = [
    "final_year_infected_count",
    "final_year_primary_incidence"
]

for column in required_columns:

    assert column in df.columns, (
        f"Missing required column: {column}"
    )

    df[column] = pd.to_numeric(
        df[column], errors="raise"
    )

    assert np.isfinite(df[column]).all()
    assert df[column].ge(0).all()

# Verify actual infection counts
assert df["final_year_infected_count"].between(
    0, 1001
).all()

assert np.allclose(
    df["final_year_infected_count"],
    np.round(df["final_year_infected_count"])
), "Infection counts must be integers."

sample_sizes = [5, 10, 50, 100, 200, 300, 1000]

outcomes = {

    "final_year_infected_count": {
        "label": "Final-year HCV infection count",
        "name": "infected_count",
        "unit": "Infected agents",
        "decimals": 1,
        "panel_title": "(a) HCV infection count"
    },

    "final_year_primary_incidence": {
        "label": "Final-year primary HCV incidence",
        "name": "primary_incidence",
        "unit": "Infections per 100 never-infected PY",
        "decimals": 2,
        "panel_title": "(b) Primary HCV incidence"
    }
}

# =====================================================
# 2. CONFIDENCE INTERVAL CALCULATION
# =====================================================

def calculate_statistics(values):

    values = np.asarray(values, dtype=float)

    assert np.isfinite(values).all()

    n = len(values)

    mean = np.mean(values)
    sd = np.std(values, ddof=1)

    mcse = sd / np.sqrt(n)

    critical = t.ppf(0.975, df=n - 1)

    half_width = critical * mcse

    ci_lower = mean - half_width
    ci_upper = mean + half_width

    return {
        "simulation_runs": n,
        "mean": mean,
        "standard_deviation": sd,
        "monte_carlo_se": mcse,
        "ci_lower": ci_lower,
        "ci_upper": ci_upper,
        "ci_width": ci_upper - ci_lower
    }


# =====================================================
# 3. RUN STABILITY ANALYSIS
# =====================================================

all_results = []

for column, info in outcomes.items():

    rows = []

    decimals = info["decimals"]

    for n in sample_sizes:

        # Nested subsets ordered by replicate ID
        values = df[column].iloc[:n]

        stats = calculate_statistics(values)

        stats["outcome"] = info["name"]
        stats["unit"] = info["unit"]

        rows.append(stats)

    results = pd.DataFrame(rows)

    # Format mean and confidence interval
    results["mean_95ci"] = results.apply(
        lambda r: (
            f"{r['mean']:.{decimals}f} "
            f"[{r['ci_lower']:.{decimals}f}, "
            f"{r['ci_upper']:.{decimals}f}]"
        ),
        axis=1
    )

    # Save full-precision numerical results
    results.to_csv(
        OUT / f"{info['name']}_stability_statistics.csv",
        index=False
    )

    all_results.append(results)

    # Display results
    print(f"\n{info['label']}")

    display_results = results[
        ["simulation_runs", "mean_95ci", "ci_width"]
    ].copy()

    display_results["ci_width"] = (
        display_results["ci_width"].map(
            lambda x: f"{x:.{decimals}f}"
        )
    )

    print(display_results.to_string(index=False))


# =====================================================
# 4. COMBINE STATISTICAL RESULTS
# =====================================================

combined = pd.concat(
    all_results,
    ignore_index=True
)

combined.to_csv(
    OUT / "combined_run_stability_statistics.csv",
    index=False
)


# =====================================================
# 5. TWO-PANEL CONFIDENCE INTERVAL WIDTH FIGURE
# =====================================================
# IMPORTANT:
# The y-axis represents CI WIDTH, not the mean.
# No error bars are plotted.
# =====================================================

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 12,
    "font.weight": "normal",
    "axes.labelweight": "normal",
    "axes.titleweight": "normal",
    "axes.labelsize": 13,
    "axes.titlesize": 13,
    "xtick.labelsize": 11,
    "ytick.labelsize": 11,
    "figure.facecolor": "white",
    "axes.facecolor": "white",
    "savefig.facecolor": "white",
    "savefig.transparent": False
})

fig, axes = plt.subplots(
    nrows=1,
    ncols=2,
    figsize=(10, 3.8),
    sharey=False
)

# Annotation offsets to reduce overlapping labels
offsets = {
    5: (6, 6),
    10: (6, 6),
    50: (6, 12),
    100: (6, 5),
    200: (0, 22),
    300: (6, 5),
    1000: (-4, 9)
}

for ax, info in zip(axes, outcomes.values()):

    data = combined.loc[
        combined["outcome"] == info["name"]
    ].sort_values("simulation_runs")

    decimals = info["decimals"]

    # Actual number of simulation runs
    x = data["simulation_runs"].to_numpy()

    # Actual confidence interval widths
    y = data["ci_width"].to_numpy()

    # Plot CI widths directly
    ax.plot(
        x,
        y,
        color="black",
        marker="o",
        linestyle="-",
        linewidth=1.4,
        markersize=4.5
    )

    # Annotate sample sizes and CI widths
    for n, width in zip(x, y):

        n = int(n)

        ax.annotate(
            f"({n}, {width:.{decimals}f})",
            xy=(n, width),
            xytext=offsets.get(n, (6, 7)),
            textcoords="offset points",
            fontsize=11,
            color="black",
            ha="right" if n == 1000 else "left",
            va="bottom"
        )

    # Panel title
    ax.set_title(
        info["panel_title"],
        fontsize=13,
        pad=10
    )

    # X-axis
    ax.set_xlabel("Simulation runs")

    ax.set_xlim(-30, 1100)

    ax.set_xticks(
        [0, 200, 400, 600, 800, 1000]
    )

    # Independent y-axis scales
    if info["name"] == "infected_count":

        ax.set_ylabel(
            "95% confidence interval width (agents)"
        )

        ax.set_ylim(
            0,
            max(55, y.max() * 1.12)
        )

        ax.set_yticks(
            [0, 10, 20, 30, 40, 50]
        )

    else:

        ax.set_ylabel(
            "95% confidence interval width"
        )

        ax.set_ylim(
            0,
            max(8.5, y.max() * 1.12)
        )

        ax.set_yticks(
            [0, 2, 4, 6, 8]
        )

    # Match the original Figure C1 style
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

    ax.spines["left"].set_linewidth(1)
    ax.spines["bottom"].set_linewidth(1)

    ax.tick_params(
        axis="both",
        direction="out",
        length=4,
        width=0.8,
        colors="black"
    )

    ax.grid(False)

# Adjust spacing between the two panels
fig.tight_layout(w_pad=3.0)

# Save the combined figure
png_file = OUT / "Figure_C1_CI_Widths.png"
pdf_file = OUT / "Figure_C1_CI_Widths.pdf"

fig.savefig(
    png_file,
    dpi=600,
    bbox_inches="tight",
    facecolor="white",
    transparent=False
)

fig.savefig(
    pdf_file,
    bbox_inches="tight",
    facecolor="white",
    transparent=False
)

# Verify that both figure files were saved
assert png_file.exists()
assert pdf_file.exists()

print("\nCONFIDENCE INTERVAL WIDTH FIGURES SAVED:")

print(png_file)
print(pdf_file)

# Display the required two-panel figure
plt.show()

plt.close(fig)


# =====================================================
# 6. APPENDIX C SUMMARY TABLE
# =====================================================

infected = combined.loc[
    combined["outcome"] == "infected_count"
].set_index("simulation_runs")

inc = combined.loc[
    combined["outcome"] == "primary_incidence"
].set_index("simulation_runs")

table = pd.DataFrame({

    "Simulation runs": sample_sizes,

    "HCV infection count mean [95% CI]": [
        infected.loc[n, "mean_95ci"]
        for n in sample_sizes
    ],

    "Infection count CI width": [
        round(infected.loc[n, "ci_width"], 1)
        for n in sample_sizes
    ],

    "Primary incidence mean [95% CI]": [
        inc.loc[n, "mean_95ci"]
        for n in sample_sizes
    ],

    "Primary incidence CI width": [
        round(inc.loc[n, "ci_width"], 2)
        for n in sample_sizes
    ]
})

table.to_csv(
    OUT / "appendix_C_summary_table.csv",
    index=False
)

table.to_excel(
    OUT / "appendix_C_summary_table.xlsx",
    index=False
)

print("\nAPPENDIX C: ASSESSMENT OF RUN STABILITY\n")

print(table.to_string(index=False))


# =====================================================
# 7. SUMMARY AT 100 REPLICATES
# =====================================================

print("\nRESULTS AT 100 SIMULATION RUNS")

for info in outcomes.values():

    row = combined.loc[
        (combined["outcome"] == info["name"])
        & (combined["simulation_runs"] == 100)
    ].iloc[0]

    decimals = info["decimals"]

    print(f"\nOutcome: {info['label']}")

    print(f"Mean [95% CI]: {row['mean_95ci']}")

    print(
        f"95% CI width: "
        f"{row['ci_width']:.{decimals}f}"
    )

    print(
        f"Monte Carlo standard error: "
        f"{row['monte_carlo_se']:.{decimals}f}"
    )


# =====================================================
# 8. COMPARISON OF 100 AND 1,000 REPLICATES
# =====================================================

print("\nCOMPARISON OF 100 AND 1,000 SIMULATION RUNS")

for info in outcomes.values():

    data = combined.loc[
        combined["outcome"] == info["name"]
    ].set_index("simulation_runs")

    decimals = info["decimals"]

    mean_100 = data.loc[100, "mean"]
    mean_1000 = data.loc[1000, "mean"]

    width_100 = data.loc[100, "ci_width"]
    width_1000 = data.loc[1000, "ci_width"]

    print(f"\nOutcome: {info['label']}")

    print(
        f"Mean at 100 runs: "
        f"{mean_100:.{decimals}f}"
    )

    print(
        f"Mean at 1,000 runs: "
        f"{mean_1000:.{decimals}f}"
    )

    print(
        f"Absolute difference in means: "
        f"{abs(mean_100 - mean_1000):.{decimals}f}"
    )

    print(
        f"CI width at 100 runs: "
        f"{width_100:.{decimals}f}"
    )

    print(
        f"CI width at 1,000 runs: "
        f"{width_1000:.{decimals}f}"
    )

print(f"\nAll results saved to:\n{OUT}")


# In[ ]:




