
CREATE PROCEDURE [dbo].[P_OrgCmpPgm_지사코드저장]
/*========================================================*/
-- 작성일	:	2016.05.18
-- 작성자	:	BSPARK
-- 설명		:	조직 등록 관리 - 지사코드 리스트 저장
-- 변경이력	:	
/*========================================================*/
 @MOD					AS	NVARCHAR(1)		=	'i' 
,@점포코드				AS	NVARCHAR(10)	=	''
,@보험사코드			AS	NVARCHAR(10)	=	''
,@등록지사코드			AS	NVARCHAR(20)	=	''
,@관리지점명			AS	NVARCHAR(100)		=	''
,@지점장명              varchar(80) = '',
@보험사지점명           varchar(100) = '',
@휴대폰                 varchar(30)= '',
@전화번호               varchar(30)= '',
@FAX                    varchar(30)= '',
@담당총무                   varchar(50) = '',
@아이디                 varchar(50) = '',
@패스워드               varchar(50) = '',
@인증번호               varchar(50) = '' 
,@비고                  as  varchar(500)    = ''
,@설계매니저            as  varchar(200)    = ''
,@등록사원코드			AS	NVARCHAR(10)	=	'' 
AS 

BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

DECLARE @YN_RETIRE	AS	NVARCHAR(1),
          @사업단 varchar(10),
          @본부 varchar(10),
		  @지점 varchar(10),
		  @팀   varchar(10),
		  @구분  varchar(1)

  -- select * from 보험사지점상세V

  select @사업단 = 사업단, @본부 = 본부,   @지점=지점, @팀=팀 from 점포마스터v where 점포코드 = @점포코드 
  
  if exists( select 'x' from 점포_원수사등록지사코드 where 점포코드 = @점포코드 and 보험사코드 = @보험사코드 )
  begin
     if @MOD = 'i'
	    set @MOD = 'u'
  end

  if @MOD = 'i' and exists(select '1' from 점포_원수사등록지사코드 where 점포코드 = @점포코드 and 보험사코드 = @보험사코드 )
  begin
          Raiserror('이미 해당 점포에 등록된 보험사자료가 있습니다...',16, 1, '', '', '')
   	      return -1
  end
  if @MOD = 'i' and exists(select '1' from 점포_원수사등록지사코드 where 점포코드 = @점포코드 and 보험사코드 = @보험사코드 and 등록지사코드 = @등록지사코드 )
  begin
          Raiserror('이미 해당 지점에 관리지점코드가 등록되어 있습니다...',16, 1, '', '', '')
   	      return -1
  end

  

  if @MOD in ('i','u') begin 
   
     if exists(select '1' from 점포_원수사등록지사코드 where 점포코드 = @점포코드 and 보험사코드 = @보험사코드 ) begin

			   update 점포_원수사등록지사코드 
			                         set 등록지사코드 = @등록지사코드,
										 관리지점명   = @관리지점명,    										 
										 보험사지점명 = @보험사지점명,
										 관리지점장     = @지점장명,
										 담당총무       = @담당총무 ,
										 설계매니저		= @설계매니저,
										 휴대폰         = @휴대폰,
										 연락처         = @전화번호,
										 FAX            = @FAX,
   										 비고           = @비고, 
										 아이디         = @아이디,
										 패스워드       = @패스워드,
										 인증번호       = @인증번호, 
   										 수정사원코드   = @등록사원코드	,
										 수정일자     = getdate()	
				where 점포코드 = @점포코드   
				  and 보험사코드 = @보험사코드           
      end 
	  else begin      
   		   insert 점포_원수사등록지사코드 (점포코드, 보험사코드, 등록지사코드, 관리지점명, 보험사지점명,관리지점장, 담당총무, 휴대폰, 연락처,설계매니저, 
		                                   FAX,아이디, 패스워드, 인증번호, 비고, 등록사원코드, 등록일자) 
   		   values (@점포코드, @보험사코드, @등록지사코드, @관리지점명, @보험사지점명, @지점장명, @담당총무, @휴대폰, @전화번호,@설계매니저,
		           @FAX,@아이디,@패스워드,@인증번호,@비고, @등록사원코드, GETDATE())
      end
   end   

   else if @MOD = 'd' begin   
       delete   a
       from     점포_원수사등록지사코드 as a
       where   점포코드   = @점포코드 
       and     보험사코드 = @보험사코드 
   end
     
		 

END


