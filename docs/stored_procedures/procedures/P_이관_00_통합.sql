
CREATE proc [dbo].[P_이관_00_통합]
as

 exec [dbo].[P_이관_01_점포마스터]
 print '--- End of P_이관_01_점포마스터 '
   
 exec [dbo].[P_이관_02_점포순서셋팅]
 print '--- P_이관_02_점포순서셋팅'
  

 exec P_이관_03_신규등록사원
 print '--- End of P_이관_03_신규등록사원 '
  