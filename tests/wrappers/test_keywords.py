from pygardenia.wrappers.records._keywords import get_keywords
import unittest

class TestKeywords(unittest.TestCase):
    def test_keywords(self):
        names = get_keywords()
        self.assertEqual(names['ybasin'], 'basin')
        self.assertEqual(names['ystep'], 'step')
