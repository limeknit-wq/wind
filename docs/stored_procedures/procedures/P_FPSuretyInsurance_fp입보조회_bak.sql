

/*========================================================*/
-- 작성일	:	2016.04.04
-- 작성자	:	S.H.J
-- 설명		:	fp입보조회
-- 변경이력	:	

-- drop PROC P_FPSuretyInsurance_fp입보조회

-- EXEC P_FPSuretyInsurance_fp입보조회  '0000000000','20200101','20200131','','','1','T','' ,'','A','','201901'
-- '0000000001',N'20160601',N'20160617',N'',N'',N'1',N'F',N'',N''

-- select * From F_ORG_TopDown('0000000001')
/*========================================================*/
 

CREATE PROC [dbo].[P_FPSuretyInsurance_fp입보조회]

 @점포코드		AS	NVARCHAR(10)=''  
,@신청일자_S	AS	NVARCHAR(10)='' 
,@신청일자_E	AS	NVARCHAR(10)='' 
,@보험상태  	AS	NVARCHAR(10)='' 
,@가입방식		AS	NVARCHAR(10)='' 
,@TABINDEX		AS	NVARCHAR(10)=''
,@갱신대상		AS	NVARCHAR(1)=''
,@송금월		AS  NVARCHAR(6)=''
,@송금상태		AS  NVARCHAR(1)=''
,@구분			AS  NVARCHAR(1)=''
,@사원코드      as  varchar(10)=''
,@청구기준년월  AS VARCHAR(6) = ''

AS

BEGIN

SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON 
 
    set @사원코드 = isnull(@사원코드,'')

	IF @TABINDEX = '0'
		BEGIN
			--신청
			SELECT	SE.신청일자
			,		SE.사원코드
			,		SE.사원명
			,		SE.주민번호
			,		SE.전화번호
			,		SE.가입방식
			,		SE.신청가입금액

			,		SE.보험시작일
			,		SE.보험종료일
			,		SE.계약시작일
			,		SE.계약종료일
			,		SE.신용조회동의여부
			,		SE.보험료

			,		SE.일련번호
			
			--,		OG.본부명_단축 AS 본부명 
			--,		OG.지사명
			,       OG.사업단명 
			,		OG.본부명 --2019.06.11 김정기 변경
			,		OG.지점명 
			,		SE.소속지점코드		
			,		OG.점포명		
			
			
			,		CASE WHEN ISNULL(HU.퇴직여부, 'F') = 'F' THEN '재직' ELSE '퇴사' END	AS 재직상태
			,		HU.직책코드					AS 직책
			
			,		SE.공제금액
			,       SE.갱신일자
			,		SE.증액금액

			,		SE.가입가능여부

			,		SE.불능사유
			,		SE.타사가입내역
			,		SE.가입가능금액
			,		SE.가능조건
			,		SE.가입금액
			,		SE.심사상태
			,		0 as CK_심사
			,		SE.심사상태 as org_심사
			,		SE.송금월
			,		SE.비고1
			,       HU2.위촉예정일
			,       SE.서울보증한도
	--		,       SE.보증보험조회동의
			,       SE.보증보험동의일자
			,       SE.APP동의일자
			,		ROW_NUMBER()OVER (ORDER BY SE.신청일자 DESC)	AS [NO]
 
	       into #tmp_심사

	  	    FROM	사원_FP입보관리	SE
					left outer JOIN 사원마스터v	HU	ON	SE.사원코드 = HU.사원코드
					inner join F_ORG_TopDown(@점포코드) OG on HU.직상점포코드 = OG.점포코드  
					left outer join 사원_입사신청서 HU2 on SE.사원코드 = HU2.입사자_사원코드

			WHERE	SE.심사상태 <> 'S02'		-- 완료건 제외
			AND		(CASE WHEN @구분 = 'A' THEN SE.신청일자 ELSE SE.계약시작일 END) BETWEEN @신청일자_S AND @신청일자_E
			AND		SE.가입방식 LIKE @가입방식 +'%'
			and     SE.사원코드 like @사원코드+'%'
			-- and     SE.신용조회동의여부 = 'T'  -- 신용정보 동의 여부 조건 추가...
			ORDER BY SE.신청일자 DESC

			 -- 신용정보 동의 여부 조건 추가...
			delete from #tmp_심사  
			  where 가입방식 = 'B' and ISNULL(신용조회동의여부,'F') <> 'T'

           -- 최종결과 조회
		   select * from #tmp_심사

		END

	ELSE IF @TABINDEX = '1' 
		BEGIN
			--승인
			SELECT	SE.일련번호
			,		SE.신청일자

			--,		OG.본부명_단축 AS 본부명
			,		OG.점포명	
		    ,		OG.사업단명
			,		OG.본부명 --2019.06.11 김정기 변경
			,		OG.지점명 
			,		SE.소속지점코드
			
			,		SE.사원코드
			,		SE.사원명
			--,		CASE WHEN ISNULL(HU.퇴직여부, 'F') = 'F' THEN '재직' ELSE '퇴사' END	AS 재직상태
			,       hu.재직구분명 as 재직상태
			,		HU.직책명_new					AS 직책
			,		HU.위촉일자
			 
			
			,		SE.주민번호

			,		SE.가입방식 
			,		SE.가입금액 - isnull(SE.감액금액,0)+isnull(SE.증액금액,0) as 가입금액
			
			
			,		SE.증권번호
			,		SE.사서함번호
			,		SE.증서번호

			,		SE.보험시작일
			,		SE.보험종료일 		
			,		SE.계약시작일
			,		SE.계약종료일

	
			--,       (case when DATEDIFF ( month , getdate(), SE.계약종료일 ) <= 2 then 'T' else 'F' end) as 갱신대상여부
			,      case when isdate(SE.보험종료일)=1 then
			          (case when DATEDIFF ( month , getdate(), convert(datetime, SUBSTRING(SE.보험종료일,1,4)+'-'+SUBSTRING(SE.보험종료일,5,2)+'-'+SUBSTRING(SE.보험종료일,7,2)+' 00:00:00') ) <= 2
			          then 'T' else 'F' end)
				   else 'F' end	  
					   as 갱신대상여부

			,		SE.보험료
			,		SE.공제금액
			,		SE.공제년월
			,		SE.증액일자
			,		SE.증액금액

			,       SE.갱신일자 
			,		SE.감액일자
			,		SE.감액금액

			,		SE.보험상태
			,		0 as CK_보험
			,		SE.보험상태 as org_보험
			,		SE.심사상태
			,		0 as CK_심사
			,		SE.심사상태 as org_심사

			,		CASE WHEN ISNULL(SE.송금상태, 'F') = 'F' THEN 0 ELSE 1 END	AS 송금상태
			,		SE.송금월

			,		0 AS 청구여부
			,		SE.최종청구일자

			,		SE.비고2
			,		SE.비고1

			,		SE.신청가입금액
			,		SE.가입가능금액
			,       SE.인정금액

			,		ROW_NUMBER()OVER (ORDER BY SE.신청일자 DESC)	AS [NO]
			,       SE.연대보증인1,  SE.연대보증인2,   SE.연대보증인3


			into #tmp
			FROM	사원_FP입보관리	SE
					LEFT OUTER JOIN 사원마스터v	HU	ON	SE.사원코드 = HU.사원코드
					inner join F_ORG_TopDown(@점포코드) OG on HU.직상점포코드 = OG.점포코드  

			WHERE	SE.심사상태 = 'S02'		--완료건만

			AND		(CASE WHEN @구분 in ('A','L') THEN SE.신청일자 ELSE SE.계약종료일 END) BETWEEN @신청일자_S AND @신청일자_E
			
			AND		ISNULL(SE.보험상태,0) LIKE @보험상태 +'%'
			
			AND		SE.가입방식 LIKE @가입방식 +'%'
			
			AND		ISNULL(SE.송금상태,0) LIKE @송금상태 +'%'

			AND     ISNULL(SE.송금월,'')  LIKE @송금월 +'%'
			and     SE.사원코드 like @사원코드+'%'
			--ORDER BY SE.신청일자 DESC
			

			if (@갱신대상 ='T')
			   select * from  #tmp where 갱신대상여부 = 'T' order by 신청일자 desc
			else 
			   select * from #tmp order by 신청일자 desc

			
		END

	ELSE IF @TABINDEX = '2'
		BEGIN
			--송금명단
			SELECT	SE.신청일자
			,		SE.사원코드
			,		SE.사원명
			,		SE.주민번호
			,		SE.전화번호
			,		SE.가입방식

			,		SE.보험료

			,		SE.송금월

			,		SE.비고2
			
			,		SE.비고1

			,		SE.일련번호
			
			--,		OG.본부
			--,		OG.본부명_단축 AS 본부명
			--,		OG.지사
			--,		OG.지사명
			,		OG.본부 --2019.06.11 김정기 변경
			,		OG.본부명
			,		OG.지점
			,		OG.지점명 
			,		SE.소속지점코드
			,		OG.점포명					AS 점포명
			
			
			,		CASE WHEN ISNULL(HU.퇴직여부, 'F') = 'F' THEN '재직' ELSE '퇴사' END	AS 재직상태
			,		HU.직책코드					AS 직책

	  
	  		FROM	사원_FP입보관리	SE
					LEFT OUTER JOIN 사원마스터v	HU	ON	SE.사원코드 = HU.사원코드
					inner join F_ORG_TopDown(@점포코드) OG on HU.직상점포코드 = OG.점포코드  

					

			WHERE   SE.가입방식 = 'A'
			AND		SE.심사상태 = 'S02'		
			AND		SE.송금상태 = 'T'
			AND     SE.송금월	LIKE @송금월 +'%'
            and     SE.사원코드 like @사원코드+'%'
			ORDER BY OG.순서3

		END

	ELSE IF @TABINDEX ='3' -- 보증보험청구
	BEGIN
		SELECT	AC.일련번호
				, AC.청구일자
				, HM.사업단명
				, HM.본부명
				, HM.지점명
				, AC.사원코드
				, HM.사원명
				--, HM.재직여부
				, hm.재직구분명 as 재직여부
				, HM.직책명_new					AS 직책
				, HM.주민번호
				, AC.가입방식
				, AC.가입금액
				, AC.증권번호
				, AC.사서함번호
				, AC.보험시작일
				, AC.보험종료일
				, AC.계약시작일
				, AC.계약종료일
				, AC.청구금액
				, AC.지급금액
				, AC.보상완료일
				, AC.최초발생년월
				, AC.미환수금액 
				, AC.비고1

				, ROW_NUMBER()OVER (ORDER BY AC.일련번호)	AS [NO]

		FROM	사원_FP입보관리_보증보험청구			AC
				INNER JOIN 사원마스터V					HM	ON AC.사원코드 = HM.사원코드
				INNER JOIN	F_ORG_TopDown(@점포코드)	CD	ON HM.직상점포코드 = CD.점포코드

		WHERE	(CASE WHEN @구분 = 'A' THEN AC.청구일자 ELSE AC.계약시작일 END)  BETWEEN @신청일자_S AND @신청일자_E
		and     AC.사원코드 like @사원코드+'%'
		ORDER BY AC.일련번호

	END


	ELSE IF @TABINDEX = '4' -- 약속어음공증 송금명당
		BEGIN
		 
			SELECT	SE.신청일자
			,		SE.사원코드
			,		SE.사원명
			,		SE.주민번호
			,		SE.전화번호
			,		SE.가입방식

			,		SE.보험료

			,		SE.송금월

			,		SE.비고2
			
			,		SE.비고1

			,		SE.일련번호
			
			--,		OG.본부
			--,		OG.본부명_단축 AS 본부명
			--,		OG.지사
			--,		OG.지사명
			,       OG.사업단
			,       OG.사업단명 
			,		OG.본부 --2019.06.11 김정기 변경
			,		OG.본부명
			,		OG.지점
			,		OG.지점명 
			,		SE.소속지점코드
			,		OG.점포명					AS 점포명
			
			
			,		CASE WHEN ISNULL(HU.퇴직여부, 'F') = 'F' THEN '재직' ELSE '퇴사' END	AS 재직상태
			,		HU.직책코드					AS 직책

	  
	  		FROM	사원_FP입보관리	SE
					LEFT OUTER JOIN 사원마스터v	HU	ON	SE.사원코드 = HU.사원코드
					inner join F_ORG_TopDown(@점포코드) OG on HU.직상점포코드 = OG.점포코드  

					

			WHERE   SE.가입방식 = 'B'
			AND		SE.심사상태 = 'S02'		
			AND		SE.송금상태 = 'T'
			AND     SE.송금월	LIKE @송금월 +'%'
			and     SE.사원코드 like @사원코드+'%'
			ORDER BY OG.순서3

		END

    ELSE IF @TABINDEX = '5' --  보증보험청구 대상자 조회
		BEGIN

 
		 select 
		            SE.일련번호
			,		SE.신청일자

			--,		OG.본부명_단축 AS 본부명
			,		OG.점포명	
			--,		OG.지사명
			,		SE.소속지점코드
			,       OG.사업단명
			,		OG.본부명--2019.06.11 김정기 변경
			,		OG.지점명 
			
			,		SE.사원코드
			,		SE.사원명
			--,		CASE WHEN ISNULL(HU.퇴직여부, 'F') = 'F' THEN '재직' ELSE '퇴사' END	AS 재직상태
			,       hu.재직구분명 as 재직상태
			,		HU.직책명_new					AS 직책
			  
			
			,		SE.주민번호

			,		SE.가입방식 
			,		SE.가입금액 - isnull(SE.감액금액,0)+isnull(SE.증액금액,0) as 가입금액
			
			
			,		SE.증권번호
			,		SE.사서함번호
			,		SE.증서번호

			,		SE.보험시작일
			,		SE.보험종료일 		
			,		SE.계약시작일
			,		SE.계약종료일

	
			--,       (case when DATEDIFF ( month , getdate(), SE.계약종료일 ) <= 2 then 'T' else 'F' end) as 갱신대상여부
			--,       '' as 갱신대상여부
			,       (case when DATEDIFF ( month , getdate(), convert(datetime, SUBSTRING(SE.계약종료일,1,4)+'-'+SUBSTRING(SE.계약종료일,5,2)+'-'+SUBSTRING(SE.계약종료일,7,2)+' 00:00:00') ) <= 2 then 'T' else 'F' end) as 갱신대상여부

			,		SE.보험료
			,		SE.공제금액
			,		SE.공제년월
			,		SE.증액일자
			,		SE.증액금액

			,       SE.갱신일자 
			,		SE.감액일자
			,		SE.감액금액

			,		SE.보험상태
			,		0 as CK_보험
			,		SE.보험상태 as org_보험
			,		SE.심사상태
			,		0 as CK_심사
			,		SE.심사상태 as org_심사

			,		CASE WHEN ISNULL(SE.송금상태, 'F') = 'F' THEN 0 ELSE 1 END	AS 송금상태
			,		SE.송금월

			,		0 AS 청구여부
			,		SE.최종청구일자

			,		SE.비고2
			,		SE.비고1

			,		SE.신청가입금액
			,		SE.가입가능금액
			,       SE.인정금액

			,       B.최초발생년월
			,       B.최종년월
			,       B.미환수금액
		  from 사원_FP입보관리 SE
		  inner join (
				 select a.사원코드, b.최초발생년월, a.지급년월 as 최종년월, a.당월금액 as 미환수금액        
				  from Pay_미환수마스터 a
				   inner join ( select 사원코드 , min(지급년월) 최초발생년월 from Pay_미환수마스터
								 where 지급년월 <  convert(varchar(6),dateadd(month,-23,@청구기준년월+'01'),112) 
								 group by 사원코드 ) b on a.사원코드 = b.사원코드 
				  where a.지급년월 = @청구기준년월 and a.당월금액 < 0
			) B on SE.사원코드 = B.사원코드 and SE.가입방식 = 'B'  -- 
          LEFT OUTER JOIN 사원마스터v	HU	ON	SE.사원코드 = HU.사원코드
		  inner join F_ORG_TopDown(@점포코드) OG on HU.직상점포코드 = OG.점포코드  
		  ORDER BY SE.신청일자 

     END

END

  