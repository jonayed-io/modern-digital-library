"""Train a tiny offline multinomial Naive Bayes model on original examples.
This educational model predicts a book category, not book quality or truth.
"""
import json,math,re
from collections import Counter
from pathlib import Path
root=Path(__file__).resolve().parent.parent
examples={
 'General':[
  'reading habits study planner personal development life learning',
  'study skills learning guide daily habits motivation success',
  'health cooking travel lifestyle guide personal journal',
  'self help time management reading learning productivity',
  'জীবন শিক্ষা পড়াশোনা অভ্যাস পরিকল্পনা সাধারণ জ্ঞান',
  'পড়াশোনা শিক্ষা সময় ব্যবস্থাপনা সফলতা অভ্যাস',
  'ভ্রমণ রান্না স্বাস্থ্য জীবন দৈনন্দিন সাধারণ',
  'reading study habits journal learning বাংলা সাধারণ শিক্ষা',
 ],
 'Literature':[
  'novel fiction story poem poetry literature drama writer',
  'poems poetry stories fiction literary novel characters',
  'short story novel literature creative writing romance',
  'drama poetry poem story author literature fiction',
  'উপন্যাস কবিতা গল্প সাহিত্য নাটক লেখক চরিত্র',
  'ছোট গল্প উপন্যাস সাহিত্য প্রেম কবিতা',
  'কবিতা কবি সাহিত্য নাটক গল্প উপন্যাস',
  'fiction novel poem বাংলা সাহিত্য গল্প কবিতা',
 ],
 'Science':[
  'physics biology chemistry science experiment laboratory research',
  'biology cells animals plants ecology science nature',
  'physics energy atoms space astronomy science experiments',
  'chemistry molecules chemical laboratory science research',
  'বিজ্ঞান পদার্থ রসায়ন জীববিজ্ঞান গবেষণা পরীক্ষা',
  'জীববিজ্ঞান কোষ প্রাণী উদ্ভিদ বিজ্ঞান প্রকৃতি',
  'পদার্থবিজ্ঞান শক্তি মহাকাশ বিজ্ঞান গবেষণা',
  'biology physics science বাংলা বিজ্ঞান পরীক্ষা',
 ],
 'Technology':[
  'programming computer software python javascript technology coding',
  'database sql api network computer technology security',
  'flutter android app coding software development programming',
  'react web python database algorithms technology computer',
  'প্রোগ্রামিং কম্পিউটার সফটওয়্যার প্রযুক্তি কোডিং',
  'ডেটাবেজ নেটওয়ার্ক কম্পিউটার প্রযুক্তি নিরাপত্তা',
  'অ্যাপ ওয়েব অ্যান্ড্রয়েড সফটওয়্যার প্রোগ্রামিং প্রযুক্তি',
  'programming database flutter প্রযুক্তি কম্পিউটার কোডিং',
 ],
 'History':[
  'history ancient civilization empire war archaeology past',
  'world history medieval empire civilization kings war',
  'bangladesh history liberation independence movement historical',
  'ancient civilization archaeology historical culture history',
  'ইতিহাস প্রাচীন সভ্যতা যুদ্ধ সাম্রাজ্য প্রত্নতত্ত্ব',
  'বাংলাদেশ ইতিহাস স্বাধীনতা মুক্তিযুদ্ধ আন্দোলন',
  'বিশ্ব ইতিহাস প্রাচীন সভ্যতা সংস্কৃতি সাম্রাজ্য',
  'history ancient war বাংলা ইতিহাস স্বাধীনতা',
 ]}
heldout=[('General','study habits reading'),('General','শিক্ষা জীবন অভ্যাস'),('Literature','novel poem story'),('Literature','সাহিত্য কবিতা গল্প'),('Science','biology chemistry physics'),('Science','বিজ্ঞান গবেষণা পরীক্ষা'),('Technology','programming database app'),('Technology','প্রযুক্তি কম্পিউটার প্রোগ্রামিং'),('History','ancient war history'),('History','ইতিহাস প্রাচীন সভ্যতা')]
tokens=lambda text:re.findall(r'[a-z]+|[\u0980-\u09ff]+',text.lower())
counts={k:Counter(t for line in rows for t in tokens(line)) for k,rows in examples.items()}
vocabulary=sorted(set().union(*(c.keys() for c in counts.values())))
model={'algorithm':'multinomial_naive_bayes','version':1,'classes':list(examples),'vocabulary':vocabulary,
 'log_prior':{k:math.log(len(rows)/sum(map(len,examples.values()))) for k,rows in examples.items()},
 'log_probability':{k:{w:math.log((counts[k][w]+1)/(sum(counts[k].values())+len(vocabulary))) for w in vocabulary} for k in examples}}
def predict(text):
 terms=[t for t in tokens(text) if t in vocabulary]
 return max(examples,key=lambda k:model['log_prior'][k]+sum(model['log_probability'][k][t] for t in terms))
correct=sum(predict(t)==k for k,t in heldout)
model['evaluation']={'training_examples':sum(map(len,examples.values())),'heldout_examples':len(heldout),'correct':correct,'accuracy':correct/len(heldout),'limitation':'Small original educational dataset; not a general benchmark.'}
target=root/'app/assets/ml/book_category.json';target.parent.mkdir(parents=True,exist_ok=True)
target.write_text(json.dumps(model,ensure_ascii=False,separators=(',',':')))
dataset=root/'ml/book_category_dataset.json';dataset.parent.mkdir(exist_ok=True)
dataset.write_text(json.dumps({'training':examples,'heldout':heldout},ensure_ascii=False,indent=2))
print(json.dumps(model['evaluation']))
