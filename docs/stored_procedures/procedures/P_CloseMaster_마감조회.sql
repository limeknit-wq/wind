-- =============================================
-- Author:		 
-- Create date: 2022.02.03
-- Description:	마감관리 조회

-- S.H.J 2016.11.08	인사관리마감 추가

-- EXEC P_CloseMaster_마감조회 'O', '0000000000' ,'202201'  
-- EXEC P_CloseMaster_마감조회 'I', '0000000000' ,'202201'  
-- EXEC P_CloseMaster_마감조회 'A', '0000000000' ,'202202' 
-- =============================================
CREATE PROCEDURE [dbo].[P_CloseMaster_마감조회] 
  @구분         as varchar(1)   = '',  -- O:조직, I:인사
  @점포코드		AS NVARCHAR(10) = '',
  @업적년월		AS NVARCHAR(6)  = ''
AS
BEGIN
	 
	SET NOCOUNT ON; 

	IF @구분 = 'O'   -- O조직마감조회
	BEGIN 
		  select a.* , case when 점포레벨 not in ('0','1','2') then (점포레벨 -1) else 점포레벨 end as 점포레벨_new	         
		    from SY_마감_점포마스터  a(nolock)
			 inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) b on a.직상점포코드 = b.점포코드
		  where 업적년월 = @업적년월
			and a.점포코드 <> '0000000000'
		  order by 순서3
		 
	END
	ELSE IF @구분 = 'I'  -- 인사마감
	BEGIN
	
		  select a.* --, b.사업단명,b.본부명, b.지점명, b.센터명, b.팀명 
		    from SY_마감_사원마스터  a(nolock)
			 inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) b on a.직상점포코드 = b.점포코드
		  where 업적년월 = @업적년월
			and a.사원코드 not in ('000000','admin')
		  order by 순서3
	   
	END

	ELSE IF @구분 = 'Z'  -- 추가지급대상자 반영된거 조회
	BEGIN
	
		  select a.* --, b.사업단명,b.본부명, b.지점명, b.센터명, b.팀명 
		    from SY_마감_지급대상자  a(nolock)
			 inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) b on a.직상점포코드 = b.점포코드
		  where 업적년월 = @업적년월
			and a.사원코드 not in ('000000','admin')
		  order by 순서3
	   
	END

	
	ELSE IF @구분 = 'A'  -- 추가지급대상자 추출용..
	BEGIN

	  declare @추가지급_업적년월 varchar(6)
	  select @추가지급_업적년월 = convert(varchar(6), dateadd(m,-1,@업적년월+'01'),112)
	
	         select @추가지급_업적년월 as 업적년월
				 ,a.사원코드 
				 ,사원명   
				 ,주민번호 
				 ,성별 
				 ,직책 
				 ,(case when 사원구분='001' then '영업사원' else '임직원' end) 사원구분
				 --,'' alowOflvNm    -- 수당직급코드
				 ,입사일자  -- as etrcDt
				 --,'' as apoDt   -- 위촉일자 = 입사일자 동일..
				 ,퇴직일자 -- as rtirDt
				 --,'' as dsmDt
				 ,a.사업단  
				 ,a.본부    
				 ,a.지점    
				 ,a.센터    
				 ,a.팀      
				 ,a.직상점포코드, a.사업단명, a.본부명, a.지점명, a.센터명, a.팀명
				 ,직급코드_new as 직급코드,직책 as 직급명
				 ,권한코드, 권한명 
				 ,조직권한코드 , 조직권한명
				 ,재직여부 , 재직구분명 ,퇴직여부
				 ,a.휴대폰, a.전화번호
				 ,주민등록지우편번호, 주민등록지주소1, 주민등록지주소2 
				 ,협회고유번호  
				 ,a.수수료등급
				 ,a.자동차등급
				 ,a.일반등급
				 ,a.적립등급
				 ,a.유지등급
				 ,a.손보등급
				 ,a.손보유지등급
				 ,a.소속지점협회코드
				 , a.생보사
				 , a.생보사자격
				, a.손보사
				, a.손보사자격
				, a.제3보자격 
				, a.변액자격
				, a.변액번호
				, a.변액일자
				, a.변액자격증종류
				,K.계좌번호 
				,K.은행코드 AS 은행 
				,K.예금주 
				,K.비고 AS 계좌비고
				,	case when	ISNULL(e.생보협회등록일자,'')='' AND ISNULL(e.손보협회등록일자,'')=''  --둘다빈값
					THEN 'N'
					WHEN (ISNULL(e.생보협회등록일자,'')<>'' AND ISNULL(e.생보협회말소일자,'')<>'' AND e.생보협회말소일자 < CONVERT(VARCHAR(8),GETDATE(),112))
						AND (ISNULL(e.손보협회등록일자,'')<>'' AND ISNULL(e.손보협회말소일자,'')<>'' AND e.손보협회말소일자 < CONVERT(VARCHAR(8),GETDATE(),112))-- 말소일자 존재 / 현재날짜기준 말소됐으면 N
					THEN 'N'
					ELSE 'Y'
					END AS 협회등록상태		
				 ,f.개명여부 
				 ,f.개명전_사원명
				 ,f.소득구분_근로소득
				 ,f.소득구분_사업소득
				 ,f.소득구분_기타소득
				 ,f.소득구분_입력항목 
		 
				  , e.생보협회경력여부
				 , e.손보협회경력여부
				 , e.생보협회등록일자
				 , e.손보협회등록일자
				 , e.생보협회말소일자
				 , e.손보협회말소일자
				 , e.생보자격구분
				 , e.손보자격구분
				 , e.생보협회보험사
				 , e.손보협회보험사
				 , e.생보교육이수여부, e.생보교육시작일자, e.생보교육종료일자, e.손보교육이수여부, e.손보교육시작일자,e.손보교육종료일자 
		   from 사원마스터_시점별V a
				  left outer join 사원_상세1 f(nolock) on a.사원코드 = f.사원코드
				  left outer join 사원_상세2 e(nolock) on a.사원코드 = e.사원코드
				  left outer join 점포마스터V i (nolock) ON i.협회지점번호 = a.소속지점협회코드 AND i.협회등록유무 = 'T' AND i.사용여부='T'
				  left outer join 사원_계좌정보 K (nolock) on a.사원코드 = K.사원코드 AND K.종료일자 = '99991231'
		   where  @업적년월+'31' between a.시작년월 and a.종료년월  
			    and 입사일자 >= @업적년월+'01'
				 
	   
	END
	 

END
 