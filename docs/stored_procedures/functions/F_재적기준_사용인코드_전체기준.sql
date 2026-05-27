-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION
-- =============================================
-- Author:		오종민
-- Create date: 2016.10.05
-- Description:	보험사 등록 FP코드로 재적인 조회

-- select * from F_재적기준_사용인코드_전체기준('20190624')
-- =============================================
CREATE FUNCTION [dbo].[F_재적기준_사용인코드_전체기준]
(	
	@기준일자	varchar(8)
)
RETURNS TABLE 
AS
RETURN 
(
	SELECT	B.직상점포코드							AS 점포코드
			,	A.사원코드
			,	max(--case 
				--when LEFT(CD.과거조직코드, 3) = 'A00' then 'T'
				--when LEFT(CD.과거조직코드, 3) = 'A90' then case when LEFT(CD.과거조직코드, 4) = 'A905' then CD.점포영업유무 else 'F' end
				--else
				 CD.점포영업유무
				--end
				)								AS 점포영업유무		--영업중인 점포만 보이게 2012.11.14	박종규 차장님 

			,	'' 접수일자  --max(D.접수일자)						AS 접수일자
			,	case isnull(max(C.특별위촉여부), 'F')
				when 'T' then 1 else 0 end			AS 특별위촉여부
			,	case isnull(max(C.모경동여부), 'F')
				when 'T' then 1 else 0 end			AS 모경동여부

            --- 유자격, 사용인 여부 
			,   case when Max(B.생보사자격) in ('001','003') then 1 else 0 end as 생보유자격여부
			,   case when Max(B.생보사자격) in ('002')       then 1 else 0 end as 생보사용인여부
			,   case when Max(B.손보사자격) in ('001','003') then 1 else 0 end as 손보유자격여부
			,   case when Max(B.손보사자격) in ('002')       then 1 else 0 end as 손보사용인여부
						
			,   case when Max(B.생보사자격) in ('001','003') and max(B.직급코드_new) ='F01' then 1 else 0 end as 생보유자격여부_FP
			,   case when Max(B.생보사자격) in ('002')       and max(B.직급코드_new) ='F01' then 1 else 0 end as 생보사용인여부_FP

			,   case when Max(B.손보사자격) in ('001','003') and max(B.직급코드_new) ='F01' then 1 else 0 end as 손보유자격여부_FP
			,   case when Max(B.손보사자격) in ('002')       and max(B.직급코드_new) ='F01' then 1 else 0 end as 손보사용인여부_FP


			,   case when max(B.직급코드_new) ='F01' then 'T' else 'F' end FP여부
			/*
			,	case isnull(max(C.생보유자격여부), 'F')
				when 'T' then 1 else 0 end			AS 생보유자격여부
			,	case isnull(max(C.손보유자격여부), 'F')
				when 'T' then 1 else 0 end			AS 손보유자격여부*/
			--,  CASE WHEN isnull(max(C.생보유자격여부), 'F') = 'T' AND isnull(max(C.손보유자격여부), 'F') = 'T' THEN 1 ELSE 0 END   전체유자격여부
			, 0 AS  전체유자격여부
			 

			,	1									AS 재적수

			,	sum(A.C101)							AS ISR101_CNT
			,	max(A.ISR101_CODE)					AS ISR101_CODE
			,	max(A.ISR101_DATE)					AS ISR101_DATE
			,	sum(A.C102)							AS ISR102_CNT
			,	max(A.ISR102_CODE)					AS ISR102_CODE
			,	max(A.ISR102_DATE)					AS ISR102_DATE
			,	sum(A.C103)							AS ISR103_CNT
			,	max(A.ISR103_CODE)					AS ISR103_CODE
			,	max(A.ISR103_DATE)					AS ISR103_DATE
			,	sum(A.C104)							AS ISR104_CNT
			,	max(A.ISR104_CODE)					AS ISR104_CODE
			,	max(A.ISR104_DATE)					AS ISR104_DATE
			,	sum(A.C105)							AS ISR105_CNT
			,	max(A.ISR105_CODE)					AS ISR105_CODE
			,	max(A.ISR105_DATE)					AS ISR105_DATE
			,	sum(A.C106)							AS ISR106_CNT
			,	max(A.ISR106_CODE)					AS ISR106_CODE
			,	max(A.ISR106_DATE)					AS ISR106_DATE
			,	sum(A.C107)							AS ISR107_CNT
			,	max(A.ISR107_CODE)					AS ISR107_CODE
			,	max(A.ISR107_DATE)					AS ISR107_DATE
			,	sum(A.C108)							AS ISR108_CNT
			,	max(A.ISR108_CODE)					AS ISR108_CODE
			,	max(A.ISR108_DATE)					AS ISR108_DATE
			,	sum(A.C109)							AS ISR109_CNT
			,	max(A.ISR109_CODE)					AS ISR109_CODE
			,	max(A.ISR109_DATE)					AS ISR109_DATE
			,	sum(A.C110)							AS ISR110_CNT
			,	max(A.ISR110_CODE)					AS ISR110_CODE
			,	max(A.ISR110_DATE)					AS ISR110_DATE
			,	sum(A.C111)							AS ISR111_CNT
			,	max(A.ISR111_CODE)					AS ISR111_CODE
			,	max(A.ISR111_DATE)					AS ISR111_DATE
			,	sum(A.C112)							AS ISR112_CNT
			,	max(A.ISR112_CODE)					AS ISR112_CODE
			,	max(A.ISR112_DATE)					AS ISR112_DATE
			,	sum(A.C113)							AS ISR113_CNT
			,	max(A.ISR113_CODE)					AS ISR113_CODE
			,	max(A.ISR113_DATE)					AS ISR113_DATE
			,	sum(A.C114)							AS ISR114_CNT
			,	max(A.ISR114_CODE)					AS ISR114_CODE
			,	max(A.ISR114_DATE)					AS ISR114_DATE
			,	sum(A.C115)							AS ISR115_CNT
			,	max(A.ISR115_CODE)					AS ISR115_CODE
			,	max(A.ISR115_DATE)					AS ISR115_DATE
			,	sum(A.C116)							AS ISR116_CNT
			,	max(A.ISR116_CODE)					AS ISR116_CODE
			,	max(A.ISR116_DATE)					AS ISR116_DATE
			,	sum(A.C117)							AS ISR117_CNT
			,	max(A.ISR117_CODE)					AS ISR117_CODE
			,	max(A.ISR117_DATE)					AS ISR117_DATE
			,	sum(A.C118)							AS ISR118_CNT
			,	max(A.ISR118_CODE)					AS ISR118_CODE
			,	max(A.ISR118_DATE)					AS ISR118_DATE
			,	sum(A.C119)							AS ISR119_CNT
			,	max(A.ISR119_CODE)					AS ISR119_CODE
			,	max(A.ISR119_DATE)					AS ISR119_DATE

			,	sum(A.C120)							AS ISR120_CNT
			,	max(A.ISR120_CODE)					AS ISR120_CODE
			,	max(A.ISR120_DATE)					AS ISR120_DATE
			,	sum(A.C121)							AS ISR121_CNT
			,	max(A.ISR121_CODE)					AS ISR121_CODE
			,	max(A.ISR121_DATE)					AS ISR121_DATE
			,	sum(A.C122)							AS ISR122_CNT
			,	max(A.ISR122_CODE)					AS ISR122_CODE
			,	max(A.ISR122_DATE)					AS ISR122_DATE
	
			,	sum(A.C201)							AS ISR201_CNT
			,	max(A.ISR201_CODE)					AS ISR201_CODE
			,	max(A.ISR201_DATE)					AS ISR201_DATE
			,	sum(A.C202)							AS ISR202_CNT
			,	max(A.ISR202_CODE)					AS ISR202_CODE
			,	max(A.ISR202_DATE)					AS ISR202_DATE
			,	sum(A.C203)							AS ISR203_CNT
			,	max(A.ISR203_CODE)					AS ISR203_CODE
			,	max(A.ISR203_DATE)					AS ISR203_DATE
			,	sum(A.C204)							AS ISR204_CNT
			,	max(A.ISR204_CODE)					AS ISR204_CODE
			,	max(A.ISR204_DATE)					AS ISR204_DATE
			,	sum(A.C205)							AS ISR205_CNT
			,	max(A.ISR205_CODE)					AS ISR205_CODE
			,	max(A.ISR205_DATE)					AS ISR205_DATE
			,	sum(A.C206)							AS ISR206_CNT
			,	max(A.ISR206_CODE)					AS ISR206_CODE
			,	max(A.ISR206_DATE)					AS ISR206_DATE
			,	sum(A.C207)							AS ISR207_CNT
			,	max(A.ISR207_CODE)					AS ISR207_CODE
			,	max(A.ISR207_DATE)					AS ISR207_DATE
			,	sum(A.C208)							AS ISR208_CNT
			,	max(A.ISR208_CODE)					AS ISR208_CODE
			,	max(A.ISR208_DATE)					AS ISR208_DATE
			,	sum(A.C209)							AS ISR209_CNT
			,	max(A.ISR209_CODE)					AS ISR209_CODE
			,	max(A.ISR209_DATE)					AS ISR209_DATE
			,	sum(A.C210)							AS ISR210_CNT
			,	max(A.ISR210_CODE)					AS ISR210_CODE
			,	max(A.ISR210_DATE)					AS ISR210_DATE
			,	sum(A.C211)							AS ISR211_CNT
			,	max(A.ISR211_CODE)					AS ISR211_CODE
			,	max(A.ISR211_DATE)					AS ISR211_DATE
			,	sum(A.C212)							AS ISR212_CNT
			,	max(A.ISR212_CODE)					AS ISR212_CODE
			,	max(A.ISR212_DATE)					AS ISR212_DATE
	from	(
			select	a.사원코드
					, sum(case when a.보험사코드 = 'ISR101' then 1 else 0 end)				AS C101
					, max(case when a.보험사코드 = 'ISR101' then a.사용인코드 else '' end)	AS ISR101_CODE
					, max(case when a.보험사코드 = 'ISR101' then a.위촉일자 else '' end)	AS ISR101_DATE
					, sum(case when a.보험사코드 = 'ISR102' then 1 else 0 end)				AS C102
					, max(case when a.보험사코드 = 'ISR102' then a.사용인코드 else '' end)	AS ISR102_CODE
					, max(case when a.보험사코드 = 'ISR102' then a.위촉일자 else '' end)	AS ISR102_DATE
					, sum(case when a.보험사코드 = 'ISR103' then 1 else 0 end)				AS C103
					, max(case when a.보험사코드 = 'ISR103' then a.사용인코드 else '' end)	AS ISR103_CODE
					, max(case when a.보험사코드 = 'ISR103' then a.위촉일자 else '' end)	AS ISR103_DATE
					, sum(case when a.보험사코드 = 'ISR104' then 1 else 0 end)				AS C104
					, max(case when a.보험사코드 = 'ISR104' then a.사용인코드 else '' end)	AS ISR104_CODE
					, max(case when a.보험사코드 = 'ISR104' then a.위촉일자 else '' end)	AS ISR104_DATE
					, sum(case when a.보험사코드 = 'ISR105' then 1 else 0 end)				AS C105
					, max(case when a.보험사코드 = 'ISR105' then a.사용인코드 else '' end)	AS ISR105_CODE
					, max(case when a.보험사코드 = 'ISR105' then a.위촉일자 else '' end)	AS ISR105_DATE
					, sum(case when a.보험사코드 = 'ISR106' then 1 else 0 end)				AS C106
					, max(case when a.보험사코드 = 'ISR106' then a.사용인코드 else '' end)	AS ISR106_CODE
					, max(case when a.보험사코드 = 'ISR106' then a.위촉일자 else '' end)	AS ISR106_DATE
					, sum(case when a.보험사코드 = 'ISR107' then 1 else 0 end)				AS C107
					, max(case when a.보험사코드 = 'ISR107' then a.사용인코드 else '' end)	AS ISR107_CODE
					, max(case when a.보험사코드 = 'ISR107' then a.위촉일자 else '' end)	AS ISR107_DATE
					, sum(case when a.보험사코드 = 'ISR108' then 1 else 0 end)				AS C108
					, max(case when a.보험사코드 = 'ISR108' then a.사용인코드 else '' end)	AS ISR108_CODE
					, max(case when a.보험사코드 = 'ISR108' then a.위촉일자 else '' end)	AS ISR108_DATE
					, sum(case when a.보험사코드 = 'ISR109' then 1 else 0 end)				AS C109
					, max(case when a.보험사코드 = 'ISR109' then a.사용인코드 else '' end)	AS ISR109_CODE
					, max(case when a.보험사코드 = 'ISR109' then a.위촉일자 else '' end)	AS ISR109_DATE
					, sum(case when a.보험사코드 = 'ISR110' then 1 else 0 end)				AS C110
					, max(case when a.보험사코드 = 'ISR110' then a.사용인코드 else '' end)	AS ISR110_CODE
					, max(case when a.보험사코드 = 'ISR110' then a.위촉일자 else '' end)	AS ISR110_DATE
					, sum(case when a.보험사코드 = 'ISR111' then 1 else 0 end)				AS C111
					, max(case when a.보험사코드 = 'ISR111' then a.사용인코드 else '' end)	AS ISR111_CODE
					, max(case when a.보험사코드 = 'ISR111' then a.위촉일자 else '' end)	AS ISR111_DATE
					, sum(case when a.보험사코드 = 'ISR112' then 1 else 0 end)				AS C112
					, max(case when a.보험사코드 = 'ISR112' then a.사용인코드 else '' end)	AS ISR112_CODE
					, max(case when a.보험사코드 = 'ISR112' then a.위촉일자 else '' end)	AS ISR112_DATE
					, sum(case when a.보험사코드 = 'ISR113' then 1 else 0 end)				AS C113
					, max(case when a.보험사코드 = 'ISR113' then a.사용인코드 else '' end)	AS ISR113_CODE
					, max(case when a.보험사코드 = 'ISR113' then a.위촉일자 else '' end)	AS ISR113_DATE
					, sum(case when a.보험사코드 = 'ISR114' then 1 else 0 end)				AS C114
					, max(case when a.보험사코드 = 'ISR114' then a.사용인코드 else '' end)	AS ISR114_CODE
					, max(case when a.보험사코드 = 'ISR114' then a.위촉일자 else '' end)	AS ISR114_DATE
					, sum(case when a.보험사코드 = 'ISR115' then 1 else 0 end)				AS C115
					, max(case when a.보험사코드 = 'ISR115' then a.사용인코드 else '' end)	AS ISR115_CODE
					, max(case when a.보험사코드 = 'ISR115' then a.위촉일자 else '' end)	AS ISR115_DATE
					, sum(case when a.보험사코드 = 'ISR116' then 1 else 0 end)				AS C116
					, max(case when a.보험사코드 = 'ISR116' then a.사용인코드 else '' end)	AS ISR116_CODE
					, max(case when a.보험사코드 = 'ISR116' then a.위촉일자 else '' end)	AS ISR116_DATE
					, sum(case when a.보험사코드 = 'ISR117' then 1 else 0 end)				AS C117
					, max(case when a.보험사코드 = 'ISR117' then a.사용인코드 else '' end)	AS ISR117_CODE
					, max(case when a.보험사코드 = 'ISR117' then a.위촉일자 else '' end)	AS ISR117_DATE
					, sum(case when a.보험사코드 = 'ISR118' then 1 else 0 end)				AS C118
					, max(case when a.보험사코드 = 'ISR118' then a.사용인코드 else '' end)	AS ISR118_CODE
					, max(case when a.보험사코드 = 'ISR118' then a.위촉일자 else '' end)	AS ISR118_DATE
					, sum(case when a.보험사코드 = 'ISR119' then 1 else 0 end)				AS C119
					, max(case when a.보험사코드 = 'ISR119' then a.사용인코드 else '' end)	AS ISR119_CODE
					, max(case when a.보험사코드 = 'ISR119' then a.위촉일자 else '' end)	AS ISR119_DATE

					, sum(case when a.보험사코드 = 'ISR120' then 1 else 0 end)				AS C120
					, max(case when a.보험사코드 = 'ISR120' then a.사용인코드 else '' end)	AS ISR120_CODE
					, max(case when a.보험사코드 = 'ISR120' then a.위촉일자 else '' end)	AS ISR120_DATE
					-- 푸르덴셜
					, sum(case when a.보험사코드 = 'ISR121' then 1 else 0 end)				AS C121
					, max(case when a.보험사코드 = 'ISR121' then a.사용인코드 else '' end)	AS ISR121_CODE
					, max(case when a.보험사코드 = 'ISR121' then a.위촉일자 else '' end)	AS ISR121_DATE
					-- IBK연금
					, sum(case when a.보험사코드 = 'ISR122' then 1 else 0 end)				AS C122
					, max(case when a.보험사코드 = 'ISR122' then a.사용인코드 else '' end)	AS ISR122_CODE
					, max(case when a.보험사코드 = 'ISR122' then a.위촉일자 else '' end)	AS ISR122_DATE
			  
					, sum(case when a.보험사코드 = 'ISR201' then 1 else 0 end)				AS C201
					, max(case when a.보험사코드 = 'ISR201' then a.사용인코드 else '' end)	AS ISR201_CODE
					, max(case when a.보험사코드 = 'ISR201' then a.위촉일자 else '' end)	AS ISR201_DATE
					, sum(case when a.보험사코드 = 'ISR202' then 1 else 0 end)				AS C202
					, max(case when a.보험사코드 = 'ISR202' then a.사용인코드 else '' end)	AS ISR202_CODE
					, max(case when a.보험사코드 = 'ISR202' then a.위촉일자 else '' end)	AS ISR202_DATE
					, sum(case when a.보험사코드 = 'ISR203' then 1 else 0 end)				AS C203
					, max(case when a.보험사코드 = 'ISR203' then a.사용인코드 else '' end)	AS ISR203_CODE
					, max(case when a.보험사코드 = 'ISR203' then a.위촉일자 else '' end)	AS ISR203_DATE
					, sum(case when a.보험사코드 = 'ISR204' then 1 else 0 end)				AS C204
					, max(case when a.보험사코드 = 'ISR204' then a.사용인코드 else '' end)	AS ISR204_CODE
					, max(case when a.보험사코드 = 'ISR204' then a.위촉일자 else '' end)	AS ISR204_DATE
					, sum(case when a.보험사코드 = 'ISR205' then 1 else 0 end)				AS C205
					, max(case when a.보험사코드 = 'ISR205' then a.사용인코드 else '' end)	AS ISR205_CODE
					, max(case when a.보험사코드 = 'ISR205' then a.위촉일자 else '' end)	AS ISR205_DATE
					, sum(case when a.보험사코드 = 'ISR206' then 1 else 0 end)				AS C206
					, max(case when a.보험사코드 = 'ISR206' then a.사용인코드 else '' end)	AS ISR206_CODE
					, max(case when a.보험사코드 = 'ISR206' then a.위촉일자 else '' end)	AS ISR206_DATE
					, sum(case when a.보험사코드 = 'ISR207' then 1 else 0 end)				AS C207
					, max(case when a.보험사코드 = 'ISR207' then a.사용인코드 else '' end)	AS ISR207_CODE
					, max(case when a.보험사코드 = 'ISR207' then a.위촉일자 else '' end)	AS ISR207_DATE
					, sum(case when a.보험사코드 = 'ISR208' then 1 else 0 end)				AS C208
					, max(case when a.보험사코드 = 'ISR208' then a.사용인코드 else '' end)	AS ISR208_CODE
					, max(case when a.보험사코드 = 'ISR208' then a.위촉일자 else '' end)	AS ISR208_DATE
					, sum(case when a.보험사코드 = 'ISR209' then 1 else 0 end)				AS C209
					, max(case when a.보험사코드 = 'ISR209' then a.사용인코드 else '' end)	AS ISR209_CODE
					, max(case when a.보험사코드 = 'ISR209' then a.위촉일자 else '' end)	AS ISR209_DATE
					, sum(case when a.보험사코드 = 'ISR210' then 1 else 0 end)				AS C210
					, max(case when a.보험사코드 = 'ISR210' then a.사용인코드 else '' end)	AS ISR210_CODE
					, max(case when a.보험사코드 = 'ISR210' then a.위촉일자 else '' end)	AS ISR210_DATE
					, sum(case when a.보험사코드 = 'ISR211' then 1 else 0 end)				AS C211
					, max(case when a.보험사코드 = 'ISR211' then a.사용인코드 else '' end)	AS ISR211_CODE
					, max(case when a.보험사코드 = 'ISR211' then a.위촉일자 else '' end)	AS ISR211_DATE
					, sum(case when a.보험사코드 = 'ISR212' then 1 else 0 end)				AS C212
					, max(case when a.보험사코드 = 'ISR212' then a.사용인코드 else '' end)	AS ISR212_CODE
					, max(case when a.보험사코드 = 'ISR212' then a.위촉일자 else '' end)	AS ISR212_DATE
			from	사원_사용인코드 as a with (nolock ) --index= idx_사원_사용인코드_정산점포코드_위촉일자_include )
					inner join 사원마스터v as b (nolock)
					on a.사원코드 = b.사원코드 and b.사원코드 not in ('130001','130002','ADMIN')
			where a.위촉일자 <= @기준일자
			-- and isnull(b.퇴직여부, 'F') = 'F'
			--and 재직구분 in ('001','100')  -- 위촉,재직자만...
			--and		isnull(a.대표코드여부, 'F') = 'F'
			--and		isnull(b.회사코드, '') <> ''
			--and		(case when isnull(a.해촉일자, '') = '' then '99991231' else a.해촉일자 end) > @기준일자
			--and		(case when isnull(b.퇴직여부, 'F') = 'F' then '99991231' else b.퇴직일자 end) > @기준일자
			group by a.사원코드
			) as A
			left outer join 사원마스터v as B(nolock)
			on A.사원코드 = B.사원코드

			left outer join 사원_상세1 as C(nolock)
			on B.사원코드 = C.사원코드 
 
			LEFT OUTER JOIN 점포마스터 CD(nolock) ON B.점포코드 = CD.점포코드
          

	where	(
			A.C101 + A.C102 + A.C103 + A.C104 + A.C105 + A.C106 + A.C107 + A.C108 + A.C109 + A.C110 + A.C111 + A.C112 + A.C113 + A.C114 + A.C115 + A.C116 + A.C117 + A.C118 + A.C119 + A.C120 + A.C121 + A.C122
		+	A.C201 + A.C202 + A.C203 + A.C204 + A.C205 + A.C206 + A.C207 + A.C208 + A.C209 + A.C210 + A.C211+ A.C212
			)
		 >	0
	and		B.사원코드 is not null
	and		B.점포코드 is not null 

	group by A.사원코드, B.직상점포코드
)
 
	   