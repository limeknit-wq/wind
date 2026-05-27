
CREATE PROCEDURE [dbo].[P_OrgCmpPgm_지사코드_본사_저장]
/*========================================================*/
-- 작성일	:	2023.09.05
-- 작성자	:	이소연
-- 설명		:	조직 등록 관리 - 지사코드(본사) 리스트 저장
-- 변경이력	:	
-- select * from 점포_원수사등록지사코드_본사관리 order by 수정일자 desc
-- EXEC [dbo].[P_OrgCmpPgm_지사코드_본사_저장] 'i', '메타리치', '대한CS본부', '리치대한들소', 'AIG손보', 61220260, '', '메가(주) 리치대한들소', NULL, NULL, '', '', '', '', '', '', '', ''
　
/*========================================================*/
 @MOD					AS	NVARCHAR(1)		=	'i' 
,@사업단명				AS	NVARCHAR(256)	=	''　
,@본부명				AS	NVARCHAR(256)	=	''
,@지점명				AS	NVARCHAR(256)	=	''　
,@보험사명			AS	NVARCHAR(256)		=	''
,@등록지사코드			AS	NVARCHAR(20)	=	''
,@관리지점명			AS	NVARCHAR(100)		=	''
,@보험사지점명                 varchar(120)= ''
,@관리지점장               varchar(120)= ''
,@휴대폰                    varchar(50)= ''
,@담당총무                   varchar(50) = ''
,@연락처                 varchar(50) = ''
,@FAX               varchar(50) = ''
,@아이디               varchar(50) = '' 
,@패스워드                  as  varchar(50)    = ''
,@인증번호            as  varchar(50)    = ''
,@설계매니저			AS	NVARCHAR(200)	=	'' 
,@비고			AS	NVARCHAR(500)	=	'' 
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
		  @구분  varchar(1),
		  @점포코드 AS NVARCHAR(10),
		  @보험사코드 AS NVARCHAR(10)


  -- select * from 보험사지점상세V

	-- 점포코드를 조회
	SELECT @점포코드 = (
		CASE 
			WHEN EXISTS (
				SELECT 1
				FROM F_ORG_TopDown('0000000000') 
				WHERE 
					레벨 = 4
					AND 사업단명 = @사업단명
					AND 본부명 = @본부명
					AND 지점명 = @지점명
					AND 사용여부 = 'T'
			) 
			THEN (
				SELECT TOP 1 점포코드
				FROM F_ORG_TopDown('0000000000') 
				WHERE 
					레벨 = 4
					AND 사업단명 = @사업단명
					AND 본부명 = @본부명
					AND 지점명 = @지점명
					AND 사용여부 = 'T'
			)
			ELSE (
				SELECT TOP 1 점포코드
				FROM F_ORG_TopDown('0000000000') 
				WHERE 
					레벨 = 4
					AND 사업단명 = @사업단명
					AND 본부명 = @본부명
					AND 지점명 = @지점명
					AND 사용여부 = 'F'
			)
		END
	)

	
	PRINT @점포코드;


	-- 점포코드가 NULL인지　확인
	IF @점포코드 IS NULL
	BEGIN
	　DECLARE @ErrorMessage NVARCHAR(255)
　　　SET @ErrorMessage = N'존재하지 않는 점포입니다. (' + COALESCE(@사업단명, '') + N' | ' + COALESCE(@본부명, '') + N' | ' + COALESCE(@지점명, '') + N')'
	  Raiserror(@ErrorMessage, 16, 1, '', '', '')
	  return -1
	END

	select @사업단 = 사업단, @본부 = 본부,   @지점=지점, @팀=팀 from 점포마스터v where 점포코드 = @점포코드 

	-- 보험사명으로 보험사코드를 조회
	SELECT @보험사코드 = CD_CODE
	FROM SY_HRCODE
	WHERE CL_CODE='IS01'　
		AND NM_CODE=@보험사명

	-- 보험사 코드가 NULL인지 확인
	IF @보험사코드 IS NULL
	BEGIN
	  DECLARE @ErrorMessage2 NVARCHAR(255)
	  SET @ErrorMessage2 = N'존재하지 않는 보험사입니다 (' + COALESCE(@보험사명, '') + N')'
	  Raiserror(@ErrorMessage2, 16, 1)
	  RETURN -1
	END


  if exists( select 'x' from 점포_원수사등록지사코드_본사관리 where 점포코드 = @점포코드 and 보험사코드 = @보험사코드　and 등록지사코드 = @등록지사코드 )
  begin
     if @MOD = 'i'
	    set @MOD = 'u'
  end

  if @MOD = 'i' and exists(select '1' from 점포_원수사등록지사코드_본사관리 where 점포코드 = @점포코드 and 보험사코드 = @보험사코드 and 등록지사코드 = @등록지사코드 )
  begin
          Raiserror('이미 해당 지점에 관리지점코드가 등록되어 있습니다...',16, 1, '', '', '')
   	      return -1
  end


  PRINT 'MOD: ' + @MOD; -- @MOD의 값을 로깅
  

  if @MOD in ('i','u') begin 
   
     if exists(select '1' from 점포_원수사등록지사코드_본사관리 where 점포코드 = @점포코드 and 보험사코드 = @보험사코드　and 등록지사코드 = @등록지사코드 ) begin

			   update 점포_원수사등록지사코드_본사관리 
			                         set 등록지사코드 = @등록지사코드,
										 관리지점명   = @관리지점명,    										 
										 보험사지점명 = @보험사지점명,
										 관리지점장     = @관리지점장,
										 담당총무       = @담당총무 ,
										 설계매니저		= @설계매니저,
										 휴대폰         = @휴대폰,
										 연락처         = @연락처,
										 FAX            = @FAX,
   										 비고           = @비고, 
										 아이디         = @아이디,
										 패스워드       = @패스워드,
										 인증번호       = @인증번호, 
   										 수정사원코드   = @등록사원코드	,
										 수정일자     = getdate()	
				where 점포코드 = @점포코드   
				  and 보험사코드 = @보험사코드  
				  and 등록지사코드 = @등록지사코드 
      end 
	  else begin      
   		   insert 점포_원수사등록지사코드_본사관리 (점포코드, 보험사코드, 등록지사코드, 관리지점명, 보험사지점명,관리지점장, 담당총무, 휴대폰, 연락처,설계매니저, 
		                                   FAX,아이디, 패스워드, 인증번호, 비고, 등록사원코드, 등록일자, 수정사원코드, 수정일자) 
   		   values (@점포코드, @보험사코드, @등록지사코드, @관리지점명, @보험사지점명, @관리지점장, @담당총무, @휴대폰, @연락처,@설계매니저,
		           @FAX,@아이디,@패스워드,@인증번호,@비고, @등록사원코드, GETDATE(), @등록사원코드, GETDATE())
      end
   end   

   else if @MOD = 'd' begin   
       -- 레코드가 존재하는지 확인
		IF EXISTS (
			SELECT 1
			FROM 점포_원수사등록지사코드_본사관리
			WHERE 점포코드 = @점포코드
			  AND 보험사코드 = @보험사코드
			  AND 등록지사코드 = @등록지사코드
		) 
		BEGIN
			DELETE FROM 점포_원수사등록지사코드_본사관리
			WHERE 점포코드 = @점포코드
			  AND 보험사코드 = @보험사코드
			  AND 등록지사코드 = @등록지사코드
		END
   end
     
		 

END


