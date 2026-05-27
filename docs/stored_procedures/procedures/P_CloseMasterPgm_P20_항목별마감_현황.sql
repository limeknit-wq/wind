
/*********************************************************************
-- 설명		:	마감 항목별 현황조회.
-- 작성일	:	 
-- 작성자	:	 

-- 마감 항목별 정보 테이블 :  select * from 마감마스터_상세항목

-- EXEC P_CloseMasterPgm_P20_항목별마감_현황 'S', '201906','','SY63','','','','','ADMIN' 
**********************************************************************/
CREATE PROC [dbo].[P_CloseMasterPgm_P20_항목별마감_현황]
 @구분				  VARCHAR(1)   = 'S',
 @업적년월			  VARCHAR(6)   = '',
 @항목아이디          int = 0, 
 @마감항목		      VARCHAR(10)  = '',    -- 인사: SY62, 계약:SY63, 수금:SY64, 수수료:SY65, 경리: SY66
 @마감항목코드   	  VARCHAR(10)  = '',
 @마감여부            varchar(1)   = '',
 @마감기준일자	      varchar(8)   = '',
 @비고		          VARCHAR(100) = '', 
 @등록사원코드		  VARCHAR(10)  = '' 
AS
  SET NOCOUNT ON;
    
  declare @마감아이디 int

  select @마감아이디 = 마감아이디 from 마감마스터 where 업적년월 = @업적년월 
  if (@마감아이디 is null) 
        insert into 마감마스터( 업적년월, 인사마감,계약마감,수수료마감,경리마감,급여오픈일, 비고,등록사원코드)		
		select @업적년월, 'N', 'N', 'N','N','','',@등록사원코드
	 
  IF @구분 = 'S'-- 수수료항목별 마감조회
  BEGIN  
       
       select @마감아이디 = 마감아이디 from 마감마스터 where 업적년월 = @업적년월 

       --1.마감년월에 자료가 없으면 기본값 저장
       IF NOT EXISTS(SELECT 'X' FROM 마감마스터_상세항목 WHERE 마감아이디 = @마감아이디 and 업적년월 = @업적년월 AND 마감항목 = @마감항목) 
	   BEGIN
          INSERT INTO 마감마스터_상세항목(마감아이디, 업적년월, 마감항목,마감항목코드,마감여부,등록사원코드)
	      SELECT @마감아이디
		        ,@업적년월
		        ,CL_CODE  
				,CD_CODE     --마감항목코드
				,'N' 
		        ,@등록사원코드 
		   FROM SY_HRCODE 
		  WHERE CL_CODE = @마감항목
		    AND CD_CODE <> '*'  
			and yn_use = 'T'
       END
       
	   --2.마감년월 자료 조회
      SELECT A.항목아이디 
	        ,A.마감아이디 
	        ,A.업적년월  
			,A.마감항목 
			,A.마감항목코드
			,B.NM_CODE 마감항목명
			,A.마감여부
			,A.마감기준일자
			,A.비고 
			,A.등록사원코드
			,C.사원명
			,A.등록일자
	    FROM 마감마스터_상세항목 A
	         inner JOIN SY_HRCODE B  (NOLOCK) ON A.마감항목코드 = B.CD_CODE AND B.CL_CODE = @마감항목 AND yn_use = 'T'   
	         LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.등록사원코드 = C.사원코드 
	   WHERE A.업적년월 = @업적년월
	     AND A.마감아이디 = @마감아이디 
		 and A.마감항목 = @마감항목
       ORDER BY B.NO_SORT
  END
  ELSE IF @구분 = 'U'   -- 수정  
  BEGIN
       UPDATE A 
          SET  마감여부				= @마감여부
		      ,마감기준일자 		= @마감기준일자
		      ,비고			        = @비고 
		      ,수정사원코드			= @등록사원코드
		      ,수정일자				= GETDATE()
	    FROM 마감마스터_상세항목 A
       WHERE 항목아이디 = @항목아이디 
  END

