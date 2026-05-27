
-- P_OrgCmpPgm_UpDept_정렬순서 '0000002083','4'
CREATE proc [dbo].[P_OrgCmpPgm_UpDept_정렬순서]
@직상점포코드   nvarchar(10) = '',
@점포레벨       nvarchar(3) = ''
as
  set nocount on;
   
     if Exists(select 'x' from 점포마스터v WHERE 직상점포코드 = @직상점포코드 ) begin

	    SELECT 	MAX(순서1) 순서1, MAX(순서3) 순서3, (SELECT 지역코드 FROM 점포마스터 WHERE 점포코드 = @직상점포코드) 지역코드, (select 점포레벨 from 점포마스터 where 점포코드 =@직상점포코드) as 점포레벨
	      FROM  점포마스터v 
	     WHERE	직상점포코드 = @직상점포코드 
		  
	 end
     else begin
        SELECT 	MAX(순서1) 순서1, MAX(순서3) 순서3, (SELECT 지역코드 FROM 점포마스터 WHERE 점포코드 = @직상점포코드) 지역코드, (select 점포레벨 from 점포마스터 where 점포코드 =@직상점포코드) as 점포레벨 
	      FROM  점포마스터v
	     WHERE	점포코드 = @직상점포코드 
     end

