"""Prove the strict all-weight signed crossing using the registered anti-Stein dilations."""
from fractions import Fraction as Q
from pathlib import Path
import os,sys
here=Path(__file__).resolve().parent;sys.path.insert(0,str(here))
os.environ['GROTHE_DILATION_BANK']='anti'
from verify_crossing import first,checked,plain_shoulder,joint_pieces,outer_pieces,reprice,check_tables,verify
from low_physical_shoulder import reprice as low_shoulder
from zero_fifth_obstruction import replay as pure_barrier,FLOOR

def main():
    from anti_controls import test as check_dilations
    check_dilations()
    check_tables(anti=True)
    case=first.curved.sparse.base.TestWeightedTightGate;case.setUpClass()
    inherited=sorted(plain_shoulder(joint_pieces(outer_pieces())),key=lambda p:p.low)
    first.check_partition(inherited,case().cells)
    outer=low_shoulder(reprice([p for p in inherited if not 18<=p.cell<=27]))
    sw0=Q('.885773796896554')
    w=Q(3348337,10**13)
    signed=verify(outer,w,Q(1,10**6),Q(442886892233389,500000000000000),71324853498460,'1.40203582')
    matched=verify(outer,w,0,sw0,71324856850649,'1.4020357')
    retuned=verify(outer,Q(712553,50000000000000),Q(1,2000000),
                   Q(221443447670433,250000000000000),71324852887303,'1.4020358395')
    same_weight=verify(outer,Q(712553,50000000000000),0,sw0,
                       71324854563399,'1.40203580')
    zero=verify(outer,Q(1,10**14),0,sw0,71324854461722,'1.40203580')
    sparse,rice,p1=pure_barrier(outer)
    checked(retuned<signed<FLOOR<zero<same_weight<matched and min(sparse,rice,p1)>FLOOR,'all-weight sign comparison')
    print(f'For every 0≤w≤1, both zero-debit prices at one common amplitude exceed {FLOOR}.')
    print(f'The larger debit saves more than {FLOOR-signed} in scalar cost.')
    print(f'The smaller debit saves more than {FLOOR-retuned} in scalar cost.')

if __name__=='__main__':main()
