






-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-05-21
-- Description: JointWork 미달성자 승인

-- '선택' 된 미달성자에 대해 승인처리. 승인 처리자는 인사변경이력출력 화면에서 jw미달로 조회시 필요하다.
-- EXEC P_JointWorkUnaccomplishSearch_01_미달성자_승인 '201905','000912','000923','1','ADMIN','','',''
-- ==================================================
CREATE PROCEDURE [dbo].[P_JointWorkUnaccomplishSearch_01_미달성자_승인]
@집계년월				AS VARCHAR(6)	--조회년월
, @사원코드				AS VARCHAR(10)
, @멘토사원코드			AS VARCHAR(10)
, @인사변경대상여부		AS VARCHAR(1)	-- 1 -> Y (승인), 0 -> N (미승인) 
, @등록사원코드			AS VARCHAR(10)
, @등록일자				AS DATETIME
, @수정사원코드			AS VARCHAR(10)
, @수정일자				AS DATETIME
AS

DECLARE @현재날짜      AS VARCHAR(8)   
,		@익월15일      AS VARCHAR(8)
,       @익월1일       as varchar(8)
,       @직상점포      varchar(10)
,       @익월          varchar(6)

--인사변경 반영기간 제한(D월+15일, =조회년월(jw일자) 기준으로 익월15일까지 인사변경반영 가능함.)
SELECT @현재날짜 = CONVERT(VARCHAR(8), GETDATE(),112)
SELECT @익월15일 = CONVERT(VARCHAR(8), DATEADD(MONTH, 1, CAST(@집계년월+'15' AS DATE)),112);

--인사변경이력출력 화면에서 사용될 적용일자 처리.
SELECT @익월1일  = CONVERT(VARCHAR(8), DATEADD(MONTH, 1, CAST(@집계년월+'01' AS DATE)),112);
select @익월 = left(@익월1일,6)

 -- select @직상점포 = 직상점포코드 from 사원마스터v where 사원코드 = @사원코드 
  
  select @직상점포 = 점포코드  -- 변경할일반점포코드
   from 점포마스터v where 지점 = (select 지점 from 사원마스터v where 사원코드 = @사원코드)  --'001097')
   and 점포명 = '일반' 

  
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
		BEGIN	
			declare @error varchar(200)
			--인사변경반영 중복체크
			IF EXISTS(
				SELECT '1' 
				FROM 사원_JW_월별미달성자_인사변경반영
				WHERE 집계년월 = @집계년월
				  AND 사원코드 = @사원코드
			)
			BEGIN
				SET @error = '이미 인사변경 반영되어 있는 사원정보입니다.'
				RAISERROR(@error,16,1)
			END

			--인사변경 반영기간 제한(D월+15일, =조회년월(jw일자) 기준으로 익월15일까지 인사변경반영 가능함.)
			IF (@현재날짜 > @익월15일)
			BEGIN
				SET @error = '인사변경반영 가능기간(JW일자의 익월 15일까지)을 초과하였습니다.'
				RAISERROR(@error,16,1)
			END

			IF NOT EXISTS(
				SELECT '1' 
				FROM 사원_JW_월별미달성자_인사변경반영
				WHERE 집계년월 = @집계년월
				  AND 사원코드 = @사원코드
			)
			BEGIN

				INSERT INTO 사원_JW_월별미달성자_인사변경반영 (
					집계년월	,인사적용일자	, 사원코드	, 멘토사원코드	, 인사변경대상여부
					, 등록사원코드	, 등록일자	
				)VALUES (
					@집계년월	,@익월1일	, @사원코드	, @멘토사원코드	
					, CASE 
						WHEN @인사변경대상여부 = '1' THEN 'Y'
					  END
					, @등록사원코드	, GETDATE()
				)
				-- 인사출력에서 조회되게...처리...
                -- set @변경후_직책 = '00027'  -- 일반
			    EXEC  P_사원_점포직책변경이력  @사원코드, '00027' , @직상점포, @익월, '인사변경신청','JW미달', @등록사원코드

			END
		END 

	
    --P_JointWorkUnaccomplishSearch_01_미달성자_승인 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


