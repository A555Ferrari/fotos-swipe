"""Runs the real server with the demo pictures in a temporary folder. pbcopy is replaced, so the clipboard stays untouched."""
import http.client, json, os, shutil, subprocess, sys, tempfile, unittest
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

class Server(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(); self.clip = self.dir + '/clip.txt'
        shutil.copytree(ROOT + '/demo/img', self.dir + '/img'); shutil.copy(ROOT + '/demo/items.json', self.dir)
        os.mkdir(self.dir + '/bin')
        with open(self.dir + '/bin/pbcopy', 'w') as f: f.write(f'#!/bin/sh\ncat > "{self.clip}"\n')
        os.chmod(self.dir + '/bin/pbcopy', 0o755)
        self.ids = [i['id'] for i in json.load(open(self.dir + '/items.json'))]; self.start()
    def start(self):
        env = dict(os.environ, FOTOS_SWIPE_DATA=self.dir, PATH=self.dir + '/bin:' + os.environ['PATH'])
        self.p = subprocess.Popen([sys.executable, '-B', ROOT + '/app/server.py'], env=env, stdout=subprocess.PIPE, text=True); self.port = int(self.p.stdout.readline())
    def stop(self): self.p.terminate(); self.p.wait(); self.p.stdout.close()
    def tearDown(self): self.stop(); shutil.rmtree(self.dir)
    def req(self, method, path, body=None, **head):
        c = http.client.HTTPConnection('127.0.0.1', self.port); c.request(method, path, json.dumps(body) if body is not None else None, head); r = c.getresponse(); d = r.read(); c.close(); return r.status, d
    def post(self, path, **body): return self.req('POST', path, body, **{'X-Swipe': '1'})[0]
    def state(self): return json.loads(self.req('GET', '/daten')[1])['state']

    def test_swipe_undo_and_restart(self):
        a, b, c = self.ids[:3]
        for i, x in ((a, 'loeschen'), (b, 'behalten'), (c, 'loeschen'), (c, 'zurueck')): self.assertEqual(self.post('/aktion', id=i, aktion=x), 200)
        want = {a: 'loeschen', b: 'behalten'}; self.assertEqual(self.state(), want)
        self.stop(); self.start(); self.assertEqual(self.state(), want)
    def test_list_and_message(self):
        self.assertEqual(self.post('/fertig', lang='de'), 400)
        for i in self.ids[:2]: self.post('/aktion', id=i, aktion='loeschen')
        for lang, word in (('de', 'Merk dir'), ('en', 'Please remember')):
            self.assertEqual(self.post('/fertig', lang=lang), 200); text = open(self.clip, encoding='utf-8').read()
            self.assertIn(word, text); self.assertIn('IMG_1024.HEIC', text); self.assertIn('--check', text); self.assertNotIn('{', text)
        self.assertEqual([x['id'] for x in json.load(open(self.dir + '/fertig.json'))['loeschen']], self.ids[:2])
        self.post('/aktion', id=self.ids[0], aktion='behalten'); self.assertFalse(os.path.exists(self.dir + '/fertig.json'))
    def test_start_over_keeps_old_log(self):
        self.post('/aktion', id=self.ids[0], aktion='loeschen'); self.assertEqual(self.post('/neu'), 200)
        self.assertEqual(self.state(), {}); self.assertEqual(len(os.listdir(self.dir + '/runden')), 1)
    def test_other_websites_are_blocked(self):
        self.assertEqual(self.req('GET', '/daten', Host='evil.example')[0], 403)
        self.assertEqual(self.req('POST', '/aktion', dict(id=self.ids[0], aktion='loeschen'))[0], 403)
        self.assertEqual(self.post('/aktion', id='../../etc', aktion='loeschen'), 400)
        self.assertEqual(self.req('GET', '/img/../items.json')[0], 404); self.assertEqual(self.req('GET', f'/img/{self.ids[0]}.jpg')[0], 200)

if __name__ == '__main__': unittest.main()
