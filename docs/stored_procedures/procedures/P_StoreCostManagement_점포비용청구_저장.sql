

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-08>
-- Description:	<Description,,>
-- select *  from 점포_임대료_집행관리 where 임대료_일련번호 = 3 and 집행년월 = '201906'
-- delete from 점포_임대료_집행관리
-- exec P_StoreCostManagement_점포비용청구_저장 'IU','4', '01','0000000341',null,null,'201901'
-- insert into 점포_임대료_집행관리(대표점포코드,  집행년월, 임대료_일련번호, 지급항목, 집행여부, 실지급일자, 지급금액 ) values ('0000000572', '201901', '5','01', 'Y','20190107', '1100000') 
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreCostManagement_점포비용청구_저장]
@MOD				varchar(2) ='',
@임대료_일련번호	AS BIGINT,
@지급항목			VARCHAR(2)='',
@대표점포코드		VARCHAR(20)='',
@실지급일자			VARCHAR(8)='',
@지급금액			numeric(18,0)=0,
@집행년월			VARCHAR(6)='',
@집행여부			VARCHAR(1)='',
@비고				VARCHAR(500)='',
@등록수정사번		VARCHAR(10)=''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	
	IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
									SELECT	1
									FROM	점포_임대료_집행관리  
									WHERE	임대료_일련번호 = @임대료_일련번호 
									AND		집행년월 = @집행년월
							)
			           
		
					INSERT INTO	점포_임대료_집행관리 
							(지급항목, 실지급일자, 지급금액, 대표점포코드, 임대료_일련번호, 집행여부, 집행년월,비고, 등록사원코드, 수정사원코드)
					SELECT	지급항목_코드
							, CASE WHEN 지급항목_월납입일 <> '말' THEN @집행년월 + 지급항목_월납입일
								   WHEN 지급항목_월납입일 = '말' THEN CONVERT(VARCHAR(8), DATEADD(Month, 1, @집행년월+'01') - DAY(@집행년월+'01'), 112)
							  END AS 실지급일자
							, 지급항목_비용
							, @대표점포코드
							, @임대료_일련번호
							, @집행여부
							, @집행년월
							, @비고
							, @등록수정사번
							, @등록수정사번
					FROM	점포_임대료_마스터 AS M
					INNER JOIN
							점포_임대료_지급항목 AS A 
					ON		A.임대료_일련번호 = M.임대료_일련번호
					WHERE	M.임대료_일련번호 = @임대료_일련번호
				
					ELSE IF ISNULL(@지급항목,'') <> ''
						
						BEGIN 
							UPDATE	점포_임대료_집행관리
				
							SET		집행년월				=	@집행년월
							,		대표점포코드			=	@대표점포코드
							,		지급항목				=	@지급항목
							,		집행여부				=	@집행여부
							,		실지급일자				=	@실지급일자
							,		지급금액				=	@지급금액
							,		수정사원코드			=	@등록수정사번
							,		수정일자				=	GETDATE()
				
							WHERE	집행년월 = @집행년월
							AND 임대료_일련번호 = @임대료_일련번호
							AND 지급항목 = @지급항목
						END

					ELSE IF ISNULL(@지급항목,'') = ''
						UPDATE 점포_임대료_집행관리
						SET		비고					=	@비고
						,		수정사원코드			=	@등록수정사번
						,		수정일자				=	GETDATE()
						WHERE	집행년월 = @집행년월
						AND 임대료_일련번호 = @임대료_일련번호
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 점포_임대료_집행관리
			WHERE		집행년월			= @집행년월 
			AND			임대료_일련번호		= @임대료_일련번호

		END


	IF @MOD = 'A' --당월데이터 일괄추가 및 저장
		BEGIN
			
			--INSERT INTO #tmp_집행관리일괄추가 (지급항목, 실지급일자, 지급금액, 대표점포코드, 본부명, 지점명, 임대료_일련번호, 집행여부, 집행년월)
			--DROP TABLE #tmp_집행관리일괄추가
			--SELECT	c.지급항목_코드 AS 지급항목
			--,		CASE WHEN 지급항목_월납입일 <> '말' THEN '201906' + 지급항목_월납입일
			--			WHEN 지급항목_월납입일 = '말' THEN CONVERT(VARCHAR(8), DATEADD(Month, 1, '201906'+'01') - DAY('201906'+'01'), 112)
			--		END AS 실지급일자
			--,		c.지급항목_비용
			--,		a.점포코드
			--,		ajm.본부명
			--,		ajm.지점명
			--,		a.임대료_일련번호
			--,		'N' AS 집행여부
			--,		'201906' AS 집행년월
			--INTO #tmp_집행관리일괄추가
			--FROM 점포_임대료_마스터 a
			--inner join 점포마스터V ajm on ajm.점포코드 = a.점포코드
			--left outer join 점포_임대료_지급항목 c on c.임대료_일련번호 = a.임대료_일련번호
			--left outer join 점포_임대료_집행관리 b on b.임대료_일련번호 = a.임대료_일련번호
			--WHERE b.임대료_일련번호 <> ANY (
			--	SELECT 임대료_일련번호 
			--	FROM 점포_임대료_집행관리
			--	WHERE 집행년월 = '201906'
			--)
			--group by a.임대료_일련번호, a.점포코드, ajm.본부명,ajm.지점명
			--,c.지급항목_코드 
			--, c.지급항목_월납입일,		c.지급항목_비용
			--order by 임대료_일련번호, 지급항목_코드


			INSERT INTO 점포_임대료_집행관리 (지급항목, 실지급일자, 지급금액, 대표점포코드, 임대료_일련번호, 집행여부, 집행년월, 등록사원코드, 수정사원코드)
			SELECT	c.지급항목_코드 AS 지급항목
			,		CASE WHEN 지급항목_월납입일 <> '말' THEN @집행년월 + 지급항목_월납입일
						WHEN 지급항목_월납입일 = '말' THEN CONVERT(VARCHAR(8), DATEADD(Month, 1, @집행년월+'01') - DAY(@집행년월+'01'), 112)
					END AS 실지급일자
			,		c.지급항목_비용 AS 지급금액
			,		a.점포코드 AS 대표점포코드
		--	,		ajm.본부명
		--	,		ajm.지점명
			,		a.임대료_일련번호
			,		'N' AS 집행여부
			,		@집행년월 AS 집행년월
			,		@등록수정사번
			,		@등록수정사번
			FROM 점포_임대료_마스터 a
			inner join 점포마스터V ajm on ajm.점포코드 = a.점포코드
			left outer join 점포_임대료_지급항목 c on c.임대료_일련번호 = a.임대료_일련번호
			left outer join 점포_임대료_집행관리 b on b.임대료_일련번호 = a.임대료_일련번호
			WHERE b.임대료_일련번호 <> ALL (
				SELECT 임대료_일련번호 
				FROM 점포_임대료_집행관리
				WHERE 집행년월 = @집행년월
			)
			AND ISNULL(c.지급항목_코드, '') <> ''
			group by a.임대료_일련번호, a.점포코드, ajm.본부명,ajm.지점명
			,c.지급항목_코드 
			, c.지급항목_월납입일,		c.지급항목_비용
			order by 임대료_일련번호, 지급항목_코드
		END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
