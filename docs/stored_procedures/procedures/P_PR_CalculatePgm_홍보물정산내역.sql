-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.28
-- Description:	홍보물 정산 내역
-- select * from IS_BROCHURE
-- drop PROCEDURE P_PR_CalculatePgm_홍보물정산내역
-- exec [P_PR_CalculatePgm_홍보물정산내역] 'S','0000000001','', '','201612','201702'
-- exec [P_PR_CalculatePgm_홍보물정산내역] 'T','0000000001','', '','201701',''

-- sp_tablespec IS_BROCHURE

-- S.H.J 2017.02.17 장동석대리요청 발송일이 입력안되어있으면 정산포함안함
-- =============================================
 

CREATE PROCEDURE [dbo].[P_PR_CalculatePgm_홍보물정산내역]
 @구분			as  varchar(1)=''
,@점포코드		AS	NVARCHAR(10)=''
,@홍보물구분	AS	NVARCHAR(10)=''
,@홍보물			AS	NVARCHAR(10)=''	
,@시작일자		AS	NVARCHAR(8)=''
,@종료일자		AS	NVARCHAR(8)=''
,@업적년월      AS  NVARCHAR(8)=''

,@적용업적년월  as  varchar(6) = ''
	
AS
BEGIN
	SET NOCOUNT ON;

 -- 집계조회.....
 if @구분 ='S' begin

	select		 
	              a.본부명
				, a.지사명, a.지점명
				, br.CD_COMPANY		as 점포코드
				--,SUM(ISNULL(CAST(S1.공제항목명 AS INT), 0))										AS 공제항목명
				,S1.공제항목명
				, br.CD_BROCHURE    as 홍보물
				, SUM(ISNULL(CAST(BR.NO_REQUEST AS INT), 0))									AS 부수
				, MAX(ISNULL(CAST(S1.단가 AS INT), 0))											AS 단가
				, SUM(ISNULL(CAST(S1.단가 AS INT), 0) * ISNULL(CAST(BR.NO_REQUEST AS INT), 0))	AS 합계
	            , br.DT_ACCYYMM 기준업적년월
	from		IS_BROCHURE BR 
				LEFT OUTER JOIN 점포마스터V				a	ON BR.CD_COMPANY = a.점포코드
				INNER JOIN 지사공제_기타공제_항목관리	S1	ON	S1.공제_대분류코드 = 'A' AND BR.CD_BROCHURE = S1.공제_상세코드
				inner join F_ORG_TopDown(@점포코드) OG on BR.CD_COMPANY  = OG.점포코드
	
	WHERE		BR.ACCYYMM BETWEEN @시작일자 AND @종료일자
	and			S1.공제_항목코드 like @홍보물구분+'%'
	and			S1.공제_상세코드 like @홍보물+'%'
	and         isnull(BR.DT_DELIVERY,'') <> '' 

	GROUP BY	a.본부명, a.지사명, a.지점명, br.CD_COMPANY, s1.공제항목명, br.CD_BROCHURE, br.DT_ACCYYMM, a.순서3
	ORDER BY	S1.공제항목명, a.순서3
 end

 
  -- 업적년월 조회.....
else if @구분 ='T' begin

	select	 a.본부명
				, a.지사명, a.지점명
				, br.CD_COMPANY		as 점포코드
				--,SUM(ISNULL(CAST(S1.공제항목명 AS INT), 0))										AS 공제항목명
				,S1.공제항목명
				, br.CD_BROCHURE    as 홍보물
				, SUM(ISNULL(CAST(BR.NO_REQUEST AS INT), 0))									AS 부수
				, MAX(ISNULL(CAST(S1.단가 AS INT), 0))											AS 단가
				, SUM(ISNULL(CAST(S1.단가 AS INT), 0) * ISNULL(CAST(BR.NO_REQUEST AS INT), 0))	AS 합계
	            , br.DT_ACCYYMM 기준업적년월
	from		IS_BROCHURE BR 
				LEFT OUTER JOIN 점포마스터V				a	ON BR.CD_COMPANY = a.점포코드
				INNER JOIN 지사공제_기타공제_항목관리	S1	ON	S1.공제_대분류코드 = 'A' AND BR.CD_BROCHURE = S1.공제_상세코드
				inner join F_ORG_TopDown(@점포코드) OG on BR.CD_COMPANY  = OG.점포코드
	
	WHERE	S1.공제_항목코드 like @홍보물구분+'%'
	and		S1.공제_상세코드 like @홍보물+'%'
	and       isnull(BR.DT_DELIVERY,'') <> '' 
	and		BR.DT_ACCYYMM = @시작일자 

	GROUP BY	a.본부명, a.지사명, a.지점명, br.CD_COMPANY, s1.공제항목명, br.CD_BROCHURE, br.DT_ACCYYMM, a.순서3
	ORDER BY	S1.공제항목명, a.순서3
 end

 -- 적용업적년월 반영하는 부분. ======================
else if @구분 = 'C' begin
    
    	   /*  update  BR 
			    set  DT_ACCYYMM = @적용업적년월
		     from  IS_BROCHURE BR
			   INNER JOIN 지사공제_기타공제_항목관리	S1	ON	S1.공제_대분류코드 = 'A' AND BR.CD_BROCHURE = S1.공제_상세코드
	          WHERE  BR.ACCYYMM BETWEEN @시작일자 AND @종료일자
 	            and	 S1.공제_항목코드 like @홍보물구분+'%'
	            and	 S1.공제_상세코드 like @홍보물+'%'
			*/
			update	IS_BROCHURE

			set		DT_ACCYYMM	= @적용업적년월

			where	ACCYYMM BETWEEN @시작일자 AND @종료일자
			and		CD_COMPANY	= @점포코드
			and		CD_BROCHURE	= @홍보물
			and       isnull(DT_DELIVERY,'') <> '' 


 end

END

