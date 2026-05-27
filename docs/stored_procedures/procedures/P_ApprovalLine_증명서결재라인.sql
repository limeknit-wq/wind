
-- =============================================
-- Author:		
-- Create date: 2016.05.25
-- Description:	사원_증명서결재라인 조회
-- =============================================
/*
  -- 증명서 승인처리 결재라인과 승인내역 조회
  -- 공용코드 : SY34, SY35 를 이용함.


  @P0 nvarchar(4000),@P1 nvarchar(4000)',N'EXEC dbo.P_CertificateIssuePgm_승인처리 
	 @P0
	, @P1
                ',N'212988',N'16524'

  -- exec [P_ApprovalLine_증명서결재라인] 'A01','201018','16545','','','L'
*/

CREATE PROCEDURE [dbo].[P_ApprovalLine_증명서결재라인]
@발급구분       VARCHAR(3) = '',  -- A01 : 증명서, A02 : 입사신청서, A03: 퇴사신청서
@발급대상사번   VARCHAR(10) = '',
@일련번호		VARCHAR(10) = '',
@실결재자       VARCHAR(10) = '',
@점포코드       varchar(10) = '',  -- 입사신청서일 경우, 사원코드가 아직 생성전이라, 점포코드를 받아서 처리
		
@MOD			VARCHAR(3) = '' -- L:결재라인찾기, R:승인권한
AS
BEGIN

	SET NOCOUNT ON;
	
	CREATE TABLE #tmp(
	  결재라인명          varchar(30) null,
	  결재라인            varchar(10) null,
	  원결재자사원코드    varchar(10) null,
	  원결재자명          varchar(30) null,
	  원결재자직책        varchar(30) null,
	  원결재자지점명      varchar(100) null
	)
	CREATE TABLE #tmp_승인(
			발급대상사번        VARCHAR(10) null,
			발급일련번호        BIGINT,
			결재라인            varchar(10) null,
			결재일자            VARCHAR(8) null,
			결재상태            VARCHAR(10) null,
			결재상태값          VARCHAR(20) null,
			--점포구분_HR        NVARCHAR(20) null,
			실결재자사원코드    VARCHAR(10) null,
			실결재자명          VARCHAR(50) null,
			실결재자직책        VARCHAR(50) null,
			실결재자지점명      VARCHAR(100) null 
			 
			)

	IF @MOD = 'L'	
		BEGIN
			-- 1. 발급대상자의 결재라인 찾기..

		 if(@발급대상사번 <> '') begin
		        insert into #tmp
				SELECT * FROM (    --  drop table #tmp
					SELECT d.NM_CODE AS 결재라인명, b.결재라인, b.결재사원코드 AS 원결재자사원코드,c.사원명 AS 원결재자명,c.직책코드 AS 원결재자직책,c.지사명 +' / '+c.지점명 AS 원결재자지점명 
					  FROM 사원마스터v a ,  
						   사원_증명서결재라인 b , 
						   사원마스터v c ,
						   SY_HRCODE d
					WHERE 
						case when @발급대상사번 <> '' then a.사원코드 else b.점포코드 end
						= ( case when @발급대상사번 <> '' then @발급대상사번 else @점포코드 end )
					  --  a.사원코드 =   @발급대상사번
					  AND (b.점포코드 = a.지사  or b.점포코드 = a.지점 or b.점포코드 = a.팀)
					  AND convert(varchar(8),getdate(),112) between 시작일자 AND 종료일자
					  AND b.결재사원코드 = c.사원코드 
					  AND d.CL_CODE = 'sy34' 
					  AND d.CD_CODE <> '*'
					  AND d.YN_USE ='T'
					  AND d.cd_code = b.결재라인    
					UNION
					 SELECT '본사승인','04','','','','본사' 
					 --  FROM 사원마스터v
					 --  WHERE 사원코드 = @본사사원코드 
					/*
					SELECT '01',사원코드,사원명,직책,소속조직명 FROM 사원마스터v WHERE 사원코드 = 'ADMIN'   -- 본사사람... 
					 */
				 ) dd
				 ORDER BY 결재라인 
		  end
		  
		  else begin  -- -- 입사신청서일 경우, 사원코드가 아직 생성전이라, 점포코드를 받아서 처리

		       insert into #tmp
			   SELECT *  FROM (    --  drop table #tmp
					SELECT d.NM_CODE AS 결재라인명, b.결재라인, b.결재사원코드 AS 원결재자사원코드,c.사원명 AS 원결재자명,c.직책코드 AS 원결재자직책,c.지사명 +' / '+c.지점명 AS 원결재자지점명 
					  FROM  
						   사원_증명서결재라인 b , 
						   사원마스터v c ,
						   SY_HRCODE d
					WHERE b.점포코드 = @점포코드
					  AND convert(varchar(8),getdate(),112) between 시작일자 AND 종료일자
					  AND b.결재사원코드 = c.사원코드 
					  AND d.CL_CODE = 'sy34' 
					  AND d.CD_CODE <> '*'
					  AND d.YN_USE ='T'
					  AND d.cd_code = b.결재라인    
					
					UNION
					
					SELECT d.NM_CODE AS 결재라인명, b.결재라인, b.결재사원코드 AS 원결재자사원코드,c.사원명 AS 원결재자명,c.직책코드 AS 원결재자직책,c.지사명 +' / '+c.지점명 AS 원결재자지점명 
					  FROM   
						   사원_증명서결재라인 b , 
						   사원마스터v c ,
						   SY_HRCODE d
					WHERE b.점포코드 = ( select 직상점포코드 from 점포마스터 where 점포코드 = @점포코드 )
					  AND convert(varchar(8),getdate(),112) between 시작일자 AND 종료일자
					  AND b.결재사원코드 = c.사원코드 
					  AND d.CL_CODE = 'sy34' 
					  AND d.CD_CODE <> '*'
					  AND d.YN_USE ='T'
					  AND d.cd_code = b.결재라인    
					
					UNION

					 SELECT '본사승인','04','','','','본사' 
					 --  FROM 사원마스터v
					 --  WHERE 사원코드 = @본사사원코드 
					/*
					SELECT '01',사원코드,사원명,직책,소속조직명 FROM 사원마스터v WHERE 사원코드 = 'ADMIN'   -- 본사사람... 
					 */
				 ) dd
				 ORDER BY 결재라인 


		  end

			-- 2. 발급일련번호의 해당 승인리스트....찾기 
		  IF @발급구분 ='A01'  -- 증명서
			BEGIN
				  INSERT INTO #tmp_승인  -- drop table #tmp_승인
				  SELECT	a.발급대상사번, b.발급일련번호,  b.결재라인, b.결재일자, b.결재상태,
							(SELECT nm_code FROM SY_HRCODE WHERE CL_CODE = 'sy35' AND CD_CODE <> '*' AND YN_USE ='T' AND cd_code = b.결재상태) 결재상태값,
							b.실결재사원코드, 
							c.사원명 실결재자명, 
							isnull(b.실결재자직책,'') as 실결재자직책, 
							c.지점명 as 실결재자지점명  
							

				   FROM		사원_증명서발급신청 a
							LEFT OUTER JOIN 사원_증명서발급승인 b on a.일련번호 = b.발급일련번호 AND B.발급구분 ='A01',
							사원마스터v c 

				 WHERE		a.일련번호 = convert(int,@일련번호) 
				   AND		b.실결재사원코드 = c.사원코드 
		    END
		
		 ELSE IF @발급구분 ='A02'  -- 입사신청서
			BEGIN
		           INSERT INTO #tmp_승인
				   SELECT	a.입사자발급사원번호, b.발급일련번호, b.결재라인, b.결재일자, b.결재상태,
							(SELECT nm_code FROM SY_HRCODE WHERE CL_CODE = 'sy35' AND CD_CODE <> '*' AND YN_USE ='T' AND cd_code = b.결재상태) 결재상태값,
							b.실결재사원코드, 
							c.사원명 실결재자명, 
							isnull(b.실결재자직책,'') as 실결재자직책, 
							c.지점명 as 실결재자지점명 
							 

				   FROM		사원_입사신청서요청 a
							LEFT OUTER JOIN 사원_증명서발급승인 b on a.일련번호 = b.발급일련번호 AND B.발급구분 ='A02',
							사원마스터v c 

				 WHERE		a.일련번호 = convert(int,@일련번호) --'15106'
				   AND		b.실결재사원코드 = c.사원코드 
			END
		  ELSE IF @발급구분 ='A03' -- 퇴사신청서
			BEGIN
		           INSERT INTO #tmp_승인
				   SELECT	a.퇴사자사번, b.발급일련번호, b.결재라인, b.결재일자, b.결재상태,
							(SELECT nm_code FROM SY_HRCODE WHERE CL_CODE = 'sy35' AND CD_CODE <> '*' AND YN_USE ='T' AND cd_code = b.결재상태) 결재상태값,
							b.실결재사원코드, 
							c.사원명 실결재자명, 
							isnull(b.실결재자직책,'') as 실결재자직책, 
							c.지점명 as 실결재자지점명 
							 

				   FROM		사원_퇴사신청서요청 a
							LEFT OUTER JOIN 사원_증명서발급승인 b on a.일련번호 = b.발급일련번호 AND B.발급구분 ='A03',
							사원마스터v c 

				 WHERE		a.일련번호 = convert(int,@일련번호)
				   AND		b.실결재사원코드 = c.사원코드 
			END
		
			--최종
			SELECT	a.결재라인명 ,a.결재라인,a.원결재자사원코드,a.원결재자명,a.원결재자직책,a.원결재자지점명 
			       ,b.발급대상사번     
				   ,b.발급일련번호     
				   --,b.결재라인         
				   ,b.결재일자         
				   ,b.결재상태         
				   ,b.결재상태값    
				   ,b.실결재자사원코드 
				   ,b.실결재자명       
				   ,b.실결재자직책     
				   ,b.실결재자지점명  
				   , (case when (a.결재라인 = '03' or a.결재라인 = '02') and isnull(b.결재상태,'')='' then 'F' else 'T' end) as 확인여부
			FROM	#tmp a
					LEFT OUTER JOIN #tmp_승인 b on a.결재라인 = b.결재라인
			ORDER BY a.결재라인 
		END

	ELSE IF @MOD = 'R' -- 승인권한 여부 02:지점장, 03:지사장 
		BEGIN
			SELECT 결재라인, '' as gbn FROM 사원_증명서결재라인
			WHERE convert(varchar(8),getdate(),112) between 시작일자 and 종료일자 
			AND 결재사원코드 = @실결재자
		END
		
		
		 


END

