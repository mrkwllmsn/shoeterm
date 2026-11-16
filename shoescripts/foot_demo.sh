#!/bin/bash
{
  printf '\033P>g size 50 10, bg #060612'
  i=0
  while [ $i -lt 16 ]; do
    y=$((i * 10))
    r=$((6 + i))
    g=$((6 + i/2))
    b=$((18 + i * 4))
    printf ', pen #%02x%02x%02x, rectf 0 %d 400 11' $r $g $b $y
    i=$((i + 1))
  done
  printf ', pen #00000055, rrectf 24 24 354 116 12'
  printf ', pen #12122e, rrectf 20 20 354 116 12'
  printf ', pen #ffffff18, rrectf 20 20 354 4 12'
  printf ', pen #ff505030, circf 360 40 36'
  printf ', pen #ff505060, circf 360 40 24'
  printf ', pen #ff6050, circf 360 40 14'
  printf ', pen #50d0ff30, circf 310 38 28'
  printf ', pen #50d0ff70, circf 310 38 16'
  printf ', pen #50d0ff, circf 310 38 8'
  printf ', pen #2a3a7a, rrect 20 20 354 116 12'
  printf ', pen #2244cc, line 30 62 370 62'
  printf ', pen #2244cc40, line 30 63 370 63'
  printf '\npen #e8eeff, textmode smooth\ntext 30 48 FOOT  VECTOR  GRAPHICS\n'
  printf 'pen #6a80cc\ntext 30 82 Native drawing protocol for foot terminal\n'
  printf 'pen #334488\ntext 30 108 shapes  lines  curves  text  alpha\n'
  printf '\033\\'
}
