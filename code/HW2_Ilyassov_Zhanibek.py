# SDS 307 — Homework 2: Logistic Regression of Reported Extramarital Affairs

# Author: Zhanibek Ilyassov

# Exported from the executed project notebook. Install requirements from requirements.txt.



# # SDS 307 — Homework 2
# **Author: Zhanibek Ilyassov**


from pathlib import Path
from datetime import date
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import statsmodels.api as sm
from sklearn.compose import ColumnTransformer
from sklearn.preprocessing import StandardScaler, OneHotEncoder
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, confusion_matrix, ConfusionMatrixDisplay


# ## Data loading, cleaning and split


out = Path.cwd() / 'hw2_figures'
out.mkdir(exist_ok=True)
raw = sm.datasets.fair.load_pandas().data
print('Access date:', date.today(), '| raw rows:', len(raw), '| missing:', raw.isna().sum().sum(), '| exact duplicates:', raw.duplicated().sum())
df = raw.dropna().drop_duplicates().copy()
y = (df.pop('affairs') > 0).astype(int)
cat = ['occupation', 'occupation_husb']
num = [c for c in df if c not in cat]
df[cat] = df[cat].astype(int).astype(str)
Xtr, Xte, ytr, yte = train_test_split(df, y, test_size=.30, stratify=y, random_state=42)
print('Clean rows:', len(df), 'class counts:', y.value_counts().sort_index().to_dict(), 'train/test:', len(ytr), len(yte))


# ## Simple logistic regression


simple = ['rate_marriage', 'yrs_married']
scaler = StandardScaler()
A = scaler.fit_transform(Xtr[simple]); B = scaler.transform(Xte[simple])
m = LogisticRegression(C=1, max_iter=2000).fit(A,ytr)
print('Simple SD:', scaler.scale_)
print(pd.DataFrame({'feature':simple,'beta':m.coef_[0],'OR':np.exp(m.coef_[0])}).to_string(index=False))
print('Simple accuracy:',m.score(B,yte))


# ## Full model and regularization


prep = ColumnTransformer([('num',StandardScaler(),num),('cat',OneHotEncoder(drop='first',handle_unknown='ignore'),cat)])
A = prep.fit_transform(Xtr); B = prep.transform(Xte)
results=[]; models={}
for c in [.01,1,100]:
    model=LogisticRegression(C=c,max_iter=2000).fit(A,ytr)
    models[c]=model
    pred=(model.predict_proba(B)[:,1]>=.5).astype(int)
    results.append([c,accuracy_score(yte,pred),np.linalg.norm(model.coef_),np.abs(model.coef_).max()])


# ## Test predictions and evaluation


model=models[1]; p=model.predict_proba(B)[:,1]; pred=(p>=.5).astype(int)
cm=confusion_matrix(yte,pred,labels=[0,1])
print('Encoded predictors:', A.shape[1]); print('Full coefficients:',pd.DataFrame({'feature':prep.get_feature_names_out(),'beta':model.coef_[0],'OR':np.exp(model.coef_[0])}).to_string(index=False))
print('First five:',pd.DataFrame({'actual':yte.to_numpy()[:5],'probability':p[:5],'class':pred[:5]}).to_string(index=False)); print('Confusion matrix:',cm)
print(pd.DataFrame(results,columns=['C','accuracy','L2 norm','max abs beta']).to_string(index=False))


# ## Class balance


plt.figure(figsize=(5,2.5)); y.value_counts().sort_index().plot.bar(rot=0,color=['#315b78','#c58645']); plt.xlabel('Reported affair (0=no, 1=yes)'); plt.ylabel('Count'); plt.tight_layout(); plt.savefig(out/'balance.png',dpi=180); plt.show(); plt.close()


# ## Confusion matrix


fig,ax=plt.subplots(figsize=(4,3)); ConfusionMatrixDisplay(cm,display_labels=[0,1]).plot(ax=ax,cmap='Blues',colorbar=False); fig.tight_layout(); fig.savefig(out/'matrix.png',dpi=180); plt.show(); plt.close(fig)


# ## Regularization plot


fig,ax=plt.subplots(figsize=(5,2.5)); ax.plot([r[0] for r in results],[r[2] for r in results],marker='o'); ax.set_xscale('log'); ax.set(xlabel='C (log scale)',ylabel='Coefficient L2 norm'); fig.tight_layout(); fig.savefig(out/'regularization.png',dpi=180); plt.show(); plt.close(fig)
