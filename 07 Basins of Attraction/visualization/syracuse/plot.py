#!/usr/bin/env python3
"""Generate paper figures from computed CSVs; no synthetic inputs."""
import argparse
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.patches as patches
import pandas as pd


def save(fig, path):
    for suffix in ('pdf','png'):
        fig.savefig(path.with_suffix('.'+suffix), dpi=220, bbox_inches='tight', pad_inches=.12)
    plt.close(fig)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--data',type=Path,default=Path('data'))
    ap.add_argument('--output',type=Path,default=Path('figures'))
    ap.add_argument('--html',action='store_true',help='also export a rotatable standalone Plotly figure')
    args=ap.parse_args(); out=args.output; out.mkdir(parents=True,exist_ok=True)
    df=pd.read_csv(args.data/'fourier_coefficients.csv'); en=pd.read_csv(args.data/'primitive_energy.csv')
    c=pd.read_csv(args.data/'affine_correlations.csv')
    df['logmag']=np.log10(df.magnitude.where(df.magnitude>0))
    grid=df.pivot(index='n',columns='k',values='logmag')
    # Explicitly mask missing exponents (not zero coefficients).
    fig,ax=plt.subplots(figsize=(7.1,3.8),layout='constrained')
    im=ax.imshow(np.ma.masked_invalid(grid.values),origin='lower',aspect='auto',interpolation='nearest',
        extent=[grid.columns.min()-.5,grid.columns.max()+.5,grid.index.min()-.5,grid.index.max()+.5])
    valid=en[en.max_k_representative<=grid.columns.max()]
    ax.scatter(valid.max_k_representative,valid.n,marker='o',facecolors='none',edgecolors='white',s=24,linewidths=.9,label='Global maximizer (one representative)')
    ax.set(xlabel=r'Exponent $k$ in $\xi=2^k\;\mathrm{mod}\;3^n$',ylabel='Level $n$',title='Primitive additive Fourier coefficients')
    ax.set_yticks(grid.index)
    fig.colorbar(im,ax=ax,label=r'$\log_{10}|\chi_n(2^k)|$')
    save(fig,out/'fourier_heatmap')
    # 3D scatter, never connect unrelated frequencies or interpolate missing values.
    fig=plt.figure(figsize=(7.5,5.7)); ax=fig.add_subplot(111,projection='3d')
    pts=df[df.n>=3].copy()
    sc=ax.scatter(pts.n,pts.k,pts.logmag,c=pts.logmag,s=10,depthshade=False,alpha=.88)
    vm=valid[valid.n>=3]; ax.plot(vm.n,vm.max_k_representative,np.log10(vm.max_magnitude),marker='o',linewidth=1.2,label='Global maximum')
    ax.set(xlabel='Level $n$',ylabel='Exponent $k$',zlabel='',title='Fourier landscape (computed frequencies)')
    ax.view_init(elev=27,azim=-128); ax.set_box_aspect((1,1.55,.9)); ax.legend(loc='upper left',fontsize=8)
    fig.colorbar(sc,ax=ax,shrink=.65,pad=.12,label=r'$\log_{10}|\chi_n(2^k)|$')
    save(fig,out/'fourier_landscape')
    fig,ax=plt.subplots(figsize=(6.8,3.5),layout='constrained')
    ax.plot(en.n,en.E_n,'o-',label=r'Primitive energy $E_n$'); ax.set(xlabel='Level $n$',ylabel=r'$E_n$',title='Finite-level primitive Fourier energy')
    ax.set_xticks(en.n); ax.grid(alpha=.22); ax.legend(); save(fig,out/'primitive_energy')
    # Correlation landscape: even d in natural order, preserving arithmetic structure.
    grid=c.pivot(index='m',columns='d',values='correlation')
    fig,ax=plt.subplots(figsize=(7.1,3.6),layout='constrained')
    im=ax.imshow(grid.values,origin='lower',aspect='auto',interpolation='nearest',extent=[grid.columns.min()-1,grid.columns.max()+1,grid.index.min()-.5,grid.index.max()+.5])
    ax.set(xlabel=r'Even parameter $d$',ylabel='Level $m$',title='Affine correlations at finite resolution'); ax.set_yticks(grid.index)
    fig.colorbar(im,ax=ax,label=r'$\mathrm{Cor}_m(g_d)$'); save(fig,out/'affine_correlations')
    # A theorem schematic: four disjoint classes in the history space.
    fig,ax=plt.subplots(figsize=(10.2,5.6)); ax.set(xlim=(0,1),ylim=(0,1)); ax.axis('off')
    def box(x,y,w,h,body,fs=11):
        ax.add_patch(patches.FancyBboxPatch((x,y),w,h,boxstyle='round,pad=0.008',fill=False,linewidth=.9))
        ax.text(x+w/2,y+h/2,body,ha='center',va='center',fontsize=fs)
    def arrow(x,y,x1,y1): ax.annotate('',(x1,y1),(x,y),arrowprops={'arrowstyle':'->','lw':.8,'shrinkA':0,'shrinkB':0})
    box(.29,.77,.42,.19,r'$f=\sigma_1+\sum_{k\geq1}\mathfrak{g}_k$'+'\n'+r'Apply $Q_n$',11)
    labels=[('Base',r'$Q_n\sigma_1$',r'$\beta_n$'),('Early: $k<n$',r'$\sum_{k<n}Q_n\mathfrak{g}_k$',r'$C_{\mathrm{rec}}\sum_{m=1}^{n-1}\beta_m$'),('Boundary: $k=n$',r'$Q_n\mathfrak{g}_n$',r'$C_{\mathrm{rec}}$'),('Late: $k>n$',r'$Q_n\mathcal{L}_n$',r'$C_{\mathrm{late}}$')]
    for j,(name,expr,bound) in enumerate(labels):
        x=.025+j*.245; cx=x+.11
        box(x,.34,.22,.28,name+'\n'+expr+'\n'+r'$L^2$ bound: '+bound,9)
        arrow(.5,.76,cx,.63); arrow(cx,.33,cx,.24)
    box(.025,.025,.955,.205,r'$\sqrt{E_n}=\|Q_nf\|_2\leq \beta_n+C_{\mathrm{rec}}\sum_{m=1}^{n-1}\beta_m+C_{\mathrm{rec}}+C_{\mathrm{late}}$'+'\n'+r'$\sum_{m\geq1}\beta_m<\infty$ gives a bound independent of $n$.',11)
    save(fig,out/'stopped_shell')
    if args.html:
        import plotly.express as px
        interactive=px.scatter_3d(pts,x='n',y='k',z='logmag',color='logmag',hover_data=['xi','magnitude','phase','energy_contribution'],title='Computed Syracuse Fourier landscape')
        interactive.update_traces(marker={'size':3}); interactive.write_html(out/'fourier_landscape.html',include_plotlyjs=True)

if __name__=='__main__': main()
