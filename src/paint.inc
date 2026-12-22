! SPDX-License-Identifier: LicenseRef-Punchcard66-NC-1.0
      integer pic(0:511,0:287)
      common /screen/ pic
      integer ink,deep,slate,blue,steelc,frost,milk,paper,sand
      integer brown,rust,orange,peach,gold,lemon,red,berry
      integer teal,mint,ice,lilac,plum,sky,sea,dim
      parameter(ink=int(z'091521'),deep=int(z'102331'))
      parameter(slate=int(z'1b3442'),blue=int(z'2d4b58'))
      parameter(steelc=int(z'527480'),frost=int(z'8eafb1'))
      parameter(milk=int(z'fff6d9'),paper=int(z'e8d9ae'))
      parameter(sand=int(z'be9d75'),brown=int(z'7d4d39'))
      parameter(rust=int(z'b7462e'),orange=int(z'ff6939'))
      parameter(peach=int(z'ffac65'),gold=int(z'ffbc3c'))
      parameter(lemon=int(z'ffea85'),red=int(z'ff4351'))
      parameter(berry=int(z'841f40'),teal=int(z'16766e'))
      parameter(mint=int(z'47e5b6'),ice=int(z'b4ffe2'))
      parameter(lilac=int(z'dca2ff'),plum=int(z'754691'))
      parameter(sky=int(z'59d3eb'),sea=int(z'23677c'))
      parameter(dim=int(z'132a38'))
