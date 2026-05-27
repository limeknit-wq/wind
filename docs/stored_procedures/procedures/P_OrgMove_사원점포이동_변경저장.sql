
/********************************************************************************
* PROCEDURE Name:  [P_사원조직변경]
* author        :  IC,KIM
* version       :  1.0
* Created       :  2017.01.19
* Modify        :  
* Overview      :  사원조직변경이동관련, 수정저장.
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
/*
select * 
--  delete
 from 사원점포이동_신청 --where 일련번호 =13

select * 
--  delete 
from 사원점포이동_상세

*/

-- P_OrgMove_사원점포이동_변경저장  N'J',N'20170306',NULL,NULL,NULL,NULL,N'ADMIN',NULL,NULL,NULL,NULL,N'12',N'T'

-- select * from 사원점포이동_신청 where 일련번호 =46

CREATE procedure [dbo].[P_OrgMove_사원점포이동_변경저장]
	@GBN             varchar(1)   = '',  -- M:신청 
    @일련번호        int          = 0,
	--@지사장승인      varchar(1)   = '',  -- T/F
	@반송처리        varchar(1) = ''  ,    -- H:반송, G:미승인
	@비고            varchar(500) = '',
	@변경사원코드    varchar(10)  = ''
as
  
set nocount on;

declare @ERR_메시지   varchar(500) 
  
if @GBN = 'M' begin

		 update a
		    set --지사장승인여부 = @지사장승인
			     승인여부  =  isnull(@반송처리,승인여부) 
			    ,비고 = @비고
				,수정사원코드 = @변경사원코드
				,수정일자 = getdate()		 
		 from 사원점포이동_신청 a
		 where 일련번호 = @일련번호     
 
			  
 end
  
   
