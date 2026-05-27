
-- =============================================
-- Author:		강지영
-- Create date: 2022.02.24
-- Description:	제재심의위일정 등록,수정,삭제

-- select * from RISK_제재심의위일정
-- select * from RISK_제재심의대상자
-- select * from 사원마스터V
-- EXEC SP_TABLESPEC '리스크_기관제재등록관리'
-- EXEC SP_TABLESPEC 'RISK_제재심의위일정'
-- =============================================

CREATE PROCEDURE [dbo].[P_RISK_제재심의위일정_저장]
  @구분				AS varchar(2)	= ''
, @심의위일련번호	AS int			 
, @기준년도			AS VARCHAR(4)	= '' 
, @심의회차			AS VARCHAR(2)	= '' 
, @심위개최일		AS VARCHAR(8)	= '' 
, @기준년월			AS VARCHAR(6)	= '' 
, @소명시작일		AS VARCHAR(8)	= '' 
, @소명종료일		AS VARCHAR(8)	= '' 
, @제재통보일		AS VARCHAR(8)	= '' 
, @제재시행일		AS VARCHAR(8)	= '' 
, @등록사원코드		AS VARCHAR(10)	= ''

as
BEGIN
   set nocount on;
   
   -- 행추가
   IF @구분 = 'I' 
   BEGIN
		
		INSERT INTO RISK_제재심의위일정(
			기준년도, 심의회차, 심위개최일, 기준년월, 소명시작일, 소명종료일, 제재통보일, 제재시행일
			, 등록사원코드, 등록일자
		)VALUES(
			@기준년도, @심의회차, @심위개최일, @기준년월, @소명시작일, @소명종료일, @제재통보일, @제재시행일
			, @등록사원코드, GETDATE()
		)
					
   END

   -- 행수정
   IF @구분 ='U'
   BEGIN

		UPDATE A

		SET		  기준년도 = @기준년도
				, 심의회차 = @심의회차
				, 심위개최일 = @심위개최일
				, 기준년월 = @기준년월
				, 소명시작일 = @소명시작일
				, 소명종료일 = @소명종료일
				, 제재통보일 = @제재통보일
				, 제재시행일 = @제재시행일
				, 수정사원코드 = @등록사원코드
				, 수정일자 = GETDATE()
		FROM	RISK_제재심의위일정 AS A
		WHERE	심의위일련번호 = @심의위일련번호

   END

   -- 행삭제
   IF @구분 ='D'
   BEGIN
		DELETE
		FROM	RISK_제재심의위일정
		WHERE	심의위일련번호 = @심의위일련번호

   END

END  