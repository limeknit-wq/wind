
CREATE PROC [dbo].[P_SawonRegMain_p03_팀관리]
@구분            nvarchar(1),
@직상점포코드    nvarchar(10)='',
@점포코드        nvarchar(10)='',
@점포명          nvarchar(50)='',
@개편사유        nvarchar(100)='',
@작업사원코드    nvarchar(10) = ''
as 
 set nocount on;
 declare @ERR_메시지 varchar(100)=''

 if @구분 = 's'
  SELECT 점포코드 팀코드,점포명,순서3 순서,지점명 as 소속지점명,직상점포코드  ,
         본부,지사,지점 , 최종개편사유 
   FROM 점포마스터V WHERE 직상점포코드 =@직상점포코드 and 사용여부 ='T' ORDER BY 순서3

 if @구분 = 'u'
    update 점포마스터 set 점포명 = @점포명, 최종개편사유=@개편사유 where 점포코드 = @점포코드 

 if @구분 = 'd'

   update 점포마스터 set 사용여부 ='F',화면표시여부='F',
          최종개편사유 = '삭제(사용불가)처리', 
		  수정일자 = getdate() ,수정사원코드 = @작업사원코드
    where 점포코드 = @점포코드 
 /*
    if exists(select 'x' from 사원마스터 where 팀 = @점포코드 ) begin

	  set @ERR_메시지 = '  하위에 소속된 사원(설계사)이 존재합니다. 삭제할수 없습니다. 본사에 문의하세요 !! ' 
	  Raiserror(@ERR_메시지,16, 1, '', '', '')
	  return 

    end
	else begin 
      
	   delete 점포마스터 where 점포코드 = @점포코드 
	   delete 점포변경이력 where 점포코드 = @점포코드
	end
  */	 
