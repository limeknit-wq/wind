


/*========================================================*/
-- 작성일	:	20190322
-- 작성자	:	김진영
-- 설명		:	신규 FP코드 등록 - 조회
-- 변경이력	:	 2019-06-12 점포코드 및 업로드등록일자 조회조건 추가

-- exec P_NewFPCodeUpload_NEW사용인코드_조회 '0000000001','20190612'
-- select * from 사원_사용인코드


/*========================================================*/
CREATE PROC [dbo].[P_NewFPCodeUpload_NEW사용인코드_조회] 
	 @점포코드			VARCHAR(10)	= ''
	 ,@업로드_등록일자	VARCHAR(8) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
   
	SELECT A.보험사코드, 사용인코드, 일련번호, A.사원코드, B.사원명, 대표코드여부, A.위촉일자, A.해촉일자
			, B.본부명
			, B.지점명
			, B.팀명
			, A.손보협회등록일
			, A.손보제3등록일
			, A.비고
	
	FROM	사원_사용인코드 AS A
	INNER JOIN 
			사원마스터V AS B 
	ON		A.사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	WHERE	업로드_등록일자 = @업로드_등록일자

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
