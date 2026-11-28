from fractions import Fraction as Q
from os import environ
RADIUS=Q('.8884') if environ.get('GROTHE_PAPER_CUBIC_RADIUS')=='1' else Q('.93')
