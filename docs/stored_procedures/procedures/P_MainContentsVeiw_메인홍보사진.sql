-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.07
-- Description:	메인 홍보 사진
-- =============================================
CREATE PROCEDURE [dbo].[P_MainContentsVeiw_메인홍보사진]
 
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	select	a.IDX ,a.CATEGORY ,a.USENOTICE ,a.NOTICEFROM ,a.NOTICETO ,a.USEIMPORTANT
    ,		a.NO_EMP ,b.사원명, a.TITLE, a.CONTENTS,a.READLEVEL, a.DELYN
	from	BO_BOARD_00002 a
			,사원마스터 b
	where	a.NO_EMP = b.사원코드
	--and (('A' = isNull(a.READLEVEL,'A')) OR a.READLEVEL like '%'+'00'+'%' OR a.READLEVEL = '')
	and		DELYN = 0
	ORDER BY REGDATE DESC	

END


