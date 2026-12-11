import urllib.request, urllib.error, json as codec
class Session:
    opener=urllib.request.build_opener(urllib.request.ProxyHandler({}))
    def __getattr__(self, method):
        def call(url,headers=None,json=None):
            req=urllib.request.Request(url, data=None if json is None else codec.dumps(json).encode(), headers={'Content-Type':'application/json',**(headers or {})},method=method.upper())
            try: res=self.opener.open(req, timeout=20)
            except urllib.error.HTTPError as e: res=e
            class Reply:
                status_code=res.code
                text=res.read().decode()
                def json(self): return codec.loads(self.text)
                def raise_for_status(self): assert self.status_code==200,self.text
            return Reply()
        return call
s=Session()
auth='http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:'
db='http://127.0.0.1:8080/v1/projects/demo-studentplanner/databases/(default)/documents/users/'
def account(email):
 data={'email':email,'password':'demo-pass-123','returnSecureToken':True}
 r=s.post(auth+'signUp?key=demo',json=data);r.raise_for_status()
 r=s.post(auth+'signInWithPassword?key=demo',json=data);r.raise_for_status()
 user=r.json();return user['localId'],{'Authorization':'Bearer '+user['idToken']}
uid,h=account('student@example.test');_,other=account('other@example.test')
url=db+uid+'/goals/first'
body={'fields':{'title':{'stringValue':'Курстық жұмыс'},'done':{'booleanValue':False}}}
def check(name,r,code):
 print(name,r.status_code,flush=True);assert r.status_code==code,r.text
check('create',s.patch(url,headers=h,json=body),200)
check('read',s.get(url,headers=h),200)
check('other account denied',s.get(url,headers=other),403)
check('anonymous denied',s.get(url),403)
body['fields']['done']['booleanValue']=True
check('update',s.patch(url,headers=h,json=body),200)
assert s.get(url,headers=h).json()['fields']['done']['booleanValue']
check('delete',s.delete(url,headers=h),200)
check('gone',s.get(url,headers=h),404)
