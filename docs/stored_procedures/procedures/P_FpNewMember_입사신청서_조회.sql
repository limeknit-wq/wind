/*

select * from 사원_입사신청서

Desc : 위촉 후보자 조회
made by IC,Kim / 하명준
2019.02.22 / 2024.01.15

P_FpNewMember_입사신청서_조회  0,'20190202','20190627','0000000001','','','002333','B'
P_FpNewMember_입사신청서_조회  22,'20190202','20190427','0000000001','','','002013',''

*/
--exec P_FpNewMember_입사신청서_조회
--NULL				
--,N''				
--,N''				
--,N'0000000001'	
--,N''				
--,NULL				
--,'001690'				
--,N''				
--,N'R'				
--,N'20190615'	

-- exec P_FpNewMember_입사신청서_조회 NULL	,N'',N'',N'0000000001',N'',NULL	,'001690',N'',N'A',N'20190619'
--  exec P_FpNewMember_입사신청서_조회_kic  0,'20190801','20190822','0000000001','','','','','',''	

-- select 등록교육수료일_생보,등록교육수료일_3보,* from 사원_입사신청서 where 입사자_사원코드 = '001690'

-- exec P_FpNewMember_입사신청서_조회 NULL,NULL,NULL,N'0000000001',NULL,NULL,NULL,NULL,N'R',N'20190619'

-- exec P_FpNewMember_입사신청서_조회 NULL,'20190701',N'20190701',N'0000000001',N'',NULL,NULL,N'R',N'B'
-- exec P_FpNewMember_입사신청서_조회 NULL,NULL,NULL,N'0000000743',NULL,NULL,NULL,NULL,N'A',N'20190701'

CREATE proc [dbo].[P_FpNewMember_입사신청서_조회] 
@일련번호          bigint = 0, 
@조회시작일        varchar(8) = '',
@조회종료일        varchar(8) = '',
@직상점포			varchar(10) ='',
@본사_진행상태     varchar(3) = '',
@사업단_진행상태     varchar(3) = '',
@멘토_사원코드     varchar(10)='',
@사원코드		   varchar(10)='', 
@조회일자구분      varchar(1)='' ,   -- A:협회등록예정일, B:신청일자

@조회구분          varchar(1) ='',
@위촉예정일		   varchar(8) ='',
@본사승인제외여부	varchar(2) =''

as
 set nocount on;
	
 	DECLARE
		@현재일자			VARCHAR(8) = ''
		,@현재년			VARCHAR(4) = ''
		,@현재월			VARCHAR(2) = ''
		,@현재일			VARCHAR(2) = ''
		,@승인단일자구분	VARCHAR(2) = ''
		,@위촉서류건수		int 

	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)
 --set @조회구분 = isnull(@조회구분, 'A')
 set @직상점포 = isnull(@직상점포,'0000000000') 

 -- 사원별 위촉서류건수
 --SELECT @위촉서류건수 = COUNT(사원코드) FROM 사원_위촉관련서류 A WHERE 사원코드 = @사원코드
 SELECT COUNT(*) AS 위촉서류건수, A.사원코드 
 INTO #사원_위촉서류건수
 FROM 사원_파일업로드 A(nolock)
 INNER JOIN 사원_후보자_영업사원 B(nolock) ON a.사원코드 = b.사원코드
 WHERE A.구분 = 'ENT'
 GROUP BY A.사원코드

 

select  a.사원코드, a.사업단코드,a.전자서명_완료여부
        ,convert(varchar(30),a.등록일자,120) as 전자서명등록일시
        ,isnull(b.계약서_발행여부,'N') as 계약서_발행여부
        ,isnull(convert(varchar(30),b.계약서_발행일시,120),'') as 계약서_발행일시
into    #tmp_전자서명
from    전자서명 as a (nolock)
inner join
        전자서명_동의내역 as b (nolock)
on      a.사원코드 = b.사원코드
and     a.사업단코드 = b.사업단코드
and     a.TX_SEQ_NO = b.TX_SEQ_NO
where   a.전자서명_완료여부 ='Y'


if (isnull(@일련번호,0) = 0 ) begin  -- 조건별 조회

   if (@조회구분 = 'A') -- 후보자에서 조회시....

	  select a.일련번호, a.신청일자, b.사업단명,b.센터명,
			   b.본부명,b.지점명,b.팀명,b.사원명, b.사원코드, 
			   a.주민번호앞+'-'+a.주민번호뒤 as 주민번호, b.권한명,
			   sogae.사원명 as 소개자,a.신청자_사원코드
			   , a.입사일자
			   
			   ,a.본사_진행상태, a.사업단_진행상태 
			   , a.사업단_승인완료일, a.사업단_승인자, a.사업단_미승인사유, SM.소속조직명 AS 사업단_승인자소속
			   , a.본사_승인완료일,  a.본사_승인자,   a.본사_미승인사유 ,  BM.소속조직명 AS 본사_승인자소속 -- c.nm_code 승인상태명
			   --,hr.NM_CODE 재직구분
			   , b.재직구분명 AS 재직구분, b.재직구분 as 재직구분코드
			   , g1.사원명 as 신청사원명
			   , '' AS 위촉서류
			   , a.우편번호
			   , a.주소 + (case when isnull(a.주소상세,'') = '' then '' else ', '+a.주소상세 end) AS 주소
			   , a.휴대폰1+'-'+a.휴대폰2+'-'+a.휴대폰3  AS 휴대폰
			   , a.생보협회_신청여부
			   , a.생보협회_자격
			   , a.생보협회_등록일자
			   , a.생보협회_경력여부
			   , a.생보협회_보험사
			   , a.손보협회_신청여부
			   , a.손보협회_자격
			   , a.손보협회_등록일자
			   , a.손보협회_경력여부
			   , a.손보협회_보험사
			   , a.직급코드
               , isnull(a.전자서명문자발송여부,'') as 전자서명문자발송여부
               , isnull(convert(varchar(30),a.전자서명문자발송일시,120),'') as 전자서명문자발송일시
			   , ISNULL(d.위촉서류건수,0) AS 위촉서류건수
			   , s.전자서명_완료여부
               , s.전자서명등록일시
               , ISNULL(a.위촉제한_여부, 'N') AS 위촉제한_여부					-- 2023-09-07 추가
               , ISNULL(a.위촉제한_이적횟수초과, 'N') AS 위촉제한_이적횟수초과	-- 2023-09-07 추가
               , ISNULL(a.위촉제한_제재이력, 'N') AS 위촉제한_제재이력          -- 2025-02-19 추가
               , ISNULL(a.위촉제한_보험사기, 'N') AS 위촉제한_보험사기			-- 2024-01-15 추가
               , ISNULL(a.상벌사항_사고사항, 'N') AS 상벌사항_사고사항			-- 2023-09-07 추가 (불완전판매)
               , ISNULL(a.상벌사항_유무, 'N') AS 상벌사항_유무					-- 2023-09-07 추가 (수당환수)
			   , ISNULL(a.위촉제한_보증보험, 'N') AS 위촉제한_보증보험			-- 2023-09-07 추가   
			   , ISNULL(a.위촉제한_이클린미제공, 'N') AS 위촉제한_이클린미제공  -- 2025-02-19 추가
			   
               , b.사업단 -- 2021-10-18 추가
		  from 사원_후보자_영업사원 a (nolock)
			 inner join 사원마스터v b(nolock) on a.사원코드 = b.사원코드 --and convert(varchar(8),dateadd(M,1,@조회종료일),112) between b.시작년월 and b.종료년월 
			 inner join F_ORG_TopDown(@직상점포) Dept on b.직상점포코드 = Dept.점포코드 
			 left outer join 사원마스터 sogae(nolock) on a.신청자_사원코드 = sogae.사원코드 
			 left outer join 사원마스터 g1(nolock) on a.신청자_사원코드 = g1.사원코드

			 left outer join 사원마스터V SM(nolock) on a.사업단_승인자 = SM.사원코드 
			 left outer join 사원마스터V BM(nolock) on a.본사_승인자 = BM.사원코드  	  
			 left outer join sy_hrcode  hr(nolock) on b.재직상세 = hr.cd_code and hr.cl_code ='HU212'
			 LEFT OUTER JOIN #사원_위촉서류건수 d on a.사원코드 = d.사원코드 
			 -- 전자서명 여부
			 left outer join #tmp_전자서명 s on a.사원코드 = s.사원코드 and b.사업단 = s.사업단코드			 

		 where  a.신청일자 between @조회시작일 and @조회종료일
		   and a.사원코드 like isnull(@사원코드,'')+'%' 
		   and a.사업단_진행상태 like @사업단_진행상태 + '%'
		   and a.본사_진행상태 like @본사_진행상태 + '%'
		   and CASE WHEN @본사승인제외여부 = 'T' THEN ISNULL(a.본사_진행상태,'') ELSE '1' END = CASE WHEN @본사승인제외여부 = 'T' THEN '' ELSE '1' END
         order by a.신청일자,a.사업단_진행상태,a.등록일자 desc
		 

    
   else
   
   
      --- 승인단 조회시...
		select a.일련번호, a.신청일자,
		       --hr3.nm_code as 교육수료, 
		       --case when isnull(a.등록교육수료일_생보,'') < isnull(a.등록교육수료일_3보,'') then a.등록교육수료일_3보 else a.등록교육수료일_생보 end as 교육수료일,
			   b.사업단명, b.센터명,
			   b.본부명,b.지점명,b.팀명,b.사원명, b.사원코드,  
		--	   a.주민번호앞+'-'+a.주민번호뒤 as 주민번호,  
			   a.주민번호앞+a.주민번호뒤 as 주민번호, 
			   b.권한명, b.권한코드, b.조직권한코드,
			   sogae.사원명 as 신청자명,a.신청자_사원코드
			   ,a.직급코드
			   ,a.직책코드

			   ,a.본사_진행상태
			   ,a.사업단_진행상태
			   ,a.사업단_승인완료일, a.사업단_승인자, a.사업단_미승인사유
				, a.본사_승인완료일,  a.본사_승인자,   a.본사_미승인사유  -- c.nm_code 승인상태명
				, case when isnull(a.생보협회_등록일자,'99991231') > isnull(a.손보협회_등록일자,'99991231') then a.손보협회_등록일자 
				when isnull(a.생보협회_등록일자,'99991231') < isnull(a.손보협회_등록일자,'99991231') then a.생보협회_등록일자 
				else a.생보협회_등록일자
				end as 입사일자
				--, hr.NM_CODE 재직구분
				
			   , b.재직구분명 AS 재직구분, b.재직구분 as 재직구분코드
				, g1.사원명 as 신청사원명
				,a.생보협회_자격
				,a.손보협회_자격
				,a.생보협회_등록일자,a.손보협회_등록일자
				,a.생보협회_보험사 ,a.손보협회_보험사
				,a.협회_고유번호
				, a.비고

			   ,LEFT(B.주민번호,6) AS 생년월일
			   ,case when a.위촉제한_신용리스크   = 'Y' then  'Y' 
					  when a.위촉제한_보험법위반 = 'Y' then 'Y'
					  when a.위촉제한_보증보험 = 'Y' then 'Y'
					  when a.위촉제한_이적횟수초과 = 'Y' then 'Y'
					  when a.위촉제한_보험사기 = 'Y' then 'Y' -- 2024년 1월 15일 추가
					  ELSE 'N'
				end AS 위촉기준미달여부

			   ,(case when a.위촉제한_신용리스크   = 'Y' then '신용Risk,'   else '' end)
			   +(case when a.위촉제한_보험법위반	   = 'N' then '보험법위반,'   else '' end)
			   +(case when a.위촉제한_보증보험	   = 'N' then '보증보험,'   else '' end)
			   +(case when a.위촉제한_이적횟수초과   = 'Y' then '보험사이동,' else '' end)
               +(case when a.위촉제한_보험사기 = 'Y' then '보험사기,' else '' end) -- 2024.07.04
               AS 위촉기준미달항목
			   --,case when isnull(FP.사원코드,'') <> '' then 'Y' else 'N' end AS 보증보험가입여부
			   --, isnull(case when (FP.가입가능여부 = 'T' ) then 'Y' else 'N' end,'N') AS 보증보험가입여부
			   --,case when isnull(FP3.사원코드,'') <> '' then 'Y' else 'N' end AS 분급대상여부
			   --, @현재년+'년 '+@현재월+'월 '+@현재일+' 일' AS 현재_년월일  , a.입과월 
			    
                , isnull(a.전자서명문자발송여부,'') as 전자서명문자발송여부
                , isnull(convert(varchar(30),a.전자서명문자발송일시,120),'') as 전자서명문자발송일시
               
                , s.전자서명_완료여부
                , s.전자서명등록일시
                , b.사업단 -- 2021-10-18 추가
                , ISNULL(a.위촉제한_여부, 'N') AS 위촉제한_여부					-- 2025.02.17 추가
		  from 사원_후보자_영업사원 a (nolock)
			 inner join 사원마스터v b(nolock) on a.사원코드 = b.사원코드 
			 inner join F_ORG_TopDown(@직상점포) Dept on b.직상점포코드 = Dept.점포코드 
			 left outer join 사원마스터 sogae(nolock) on a.신청자_사원코드 = sogae.사원코드 
			 
			 left outer join 사원_사용인코드 b1(nolock)      on a.사원코드 = b1.사원코드  and b1.보험사코드 = 'ISR112'     and isnull(b1.해촉일자,'') in ('','99991231')
			 left outer join 사원_사용인코드 sogae1(nolock)  on a.신청자_사원코드 = sogae1.사원코드  and sogae1.보험사코드 = 'ISR112' and isnull(sogae1.해촉일자,'') in ('','99991231')
			 	 
		
           --  left outer join 점포_원수사등록지사코드 oj(nolock) on b.지점 = oj.점포코드 and oj.보험사코드 = 'ISR112'

			 left outer join 사원마스터 g1(nolock) on a.신청자_사원코드 = g1.사원코드 	  
			 left outer join sy_hrcode  hr(nolock) on b.재직상세 = hr.cd_code and hr.cl_code ='HU212'	 	 

			  -- 전자서명 여부
			 left outer join #tmp_전자서명 s on a.사원코드 = s.사원코드 and b.사업단 = s.사업단코드		

			 --left outer join 사원_FP입보관리 FP3 (nolock) on a.사원코드 = FP3.사원코드 AND FP3.가입방식 ='R' -- 분급대상자..

		    --and a.사원코드  like isnull(@사원코드,'')+'%'
		    --and isnull(a.위촉예정일,'') like isnull(@위촉예정일,'')+'%'
		   --and a.진행상태 not in ('06') -- 미위촉퇴사는 제외...

		   WHERE (CASE WHEN @조회일자구분 = 'A' THEN (case when isnull(a.생보협회_등록일자,'99991231') > isnull(a.손보협회_등록일자,'99991231') then a.손보협회_등록일자 
				when isnull(a.생보협회_등록일자,'99991231')  <=  isnull(a.손보협회_등록일자,'99991231') then a.생보협회_등록일자 end)
				WHEN @조회일자구분 = 'B' THEN a.신청일자
				END		   
		   ) 		   BETWEEN @조회시작일 AND @조회종료일
		   and a.본사_진행상태 like isnull(@본사_진행상태,'')+'%'
		   and a.사업단_진행상태 = '02'
		   and a.사원코드 like isnull(@사원코드,'') + '%'
		   and CASE WHEN @본사승인제외여부 = 'T' THEN ISNULL(a.본사_진행상태,'') ELSE '1' END = CASE WHEN @본사승인제외여부 = 'T' THEN '' ELSE '1' END
         order by a.본사_진행상태 ,a.신청일자 desc,a.입사일자 --a.등록일자 desc
		  

   end
else begin   -- 일련번호를 가지고 상세 조회

     select a.일련번호             
			, a.신청일자             
			, a.신청자_사원코드 
			, a.본사_진행상태
			, a.사업단_진행상태           
			, a.사업단_승인완료일	
			, a.사업단_승인자		
			, a.사업단_미승인사유
			, SM.사원명				AS 사업단_승인자명
			, SM.소속조직명			AS 사업단_승인자소속
		   , a.입사일자
			, a.본사_승인완료일		
			, a.본사_승인자			
			, BM.사원명				AS 본사_승인자명  
			, BM.소속조직명			AS 본사_승인자소속   
			, a.본사_미승인사유

			, a.직상점포 
			, a.직상점포 AS 점포코드            
			, a.성명                 
			, a.사원코드             
			, a.주민번호앞           
			, a.주민번호뒤           
			, a.증명사진_파일명      
			, a.증명사진_파일경로    
			, a.영문명               
			, a.직급코드             
			, a.직책코드             
			, a.권한코드             
			, a.우편번호             
			, a.주소                 
			, a.주소상세             
			, a.휴대폰1              
			, a.휴대폰2              
			, a.휴대폰3              
			, a.이메일               
			, a.소득구분             
			, a.유치사원
			, YM.사원명 AS 유치사원명
			, YM.소속조직명 AS 유치사원소속           
			, a.실제생일             
			, a.생일음양             
			, a.생보협회_신청여부    
			, a.생보협회_자격        
			, a.생보협회_경력여부
			, a.협회_고유번호
			, a.생보협회_등록일자
			, a.생보협회_보험사    
			, a.손보협회_신청여부    
			, a.손보협회_자격        
			, a.손보협회_경력여부
			, a.손보협회_등록일자  
			, a.손보협회_보험사
			, a.변액_자격유무        
			, a.변액_자격취득일      
			, a.변액_자격번호        
			, a.변액_자격증종류      
			, a.내외국인             
			, a.국적                 
			, a.체류정보             
			, a.개명여부             
			, a.개명전이름           
			, a.상벌사항_유무
			, a.상벌사항_제재사항   
			, a.상벌사항_제재일자  
			, a.상벌사항_사고시작일 
			, a.상벌사항_사고종료일 
			, a.상벌사항_사고사항	         
			, a.계좌_관계            
			, a.계좌_은행코드        
			, a.계좌_예금주          
			, a.계좌_계좌번호        
			, a.계좌_비고   
			
			-- 후보자 심사 상세화
			, a.서울보증보험_신청여부
			, a.서울보증보험_가입금액
			, a.서울보증보험_동의여부
			, a.서울보증보험_결과    
			, a.산재보험             
			, a.산재보험_미신청사유  
			, a.산재보험_적용제외

			, a.위촉제한_신용리스크
			, a.위촉제한_보증보험   
			, a.위촉제한_보험법위반  
			, a.위촉제한_이적횟수초과
			, ISNULL(a.위촉제한_여부, 'N') AS 위촉제한_여부 -- 2023-09-07 추가
			-- 위촉제한_상벌사항 
			, ISNULL(a.위촉제한_보험사기, 'N') AS 위촉제한_보험사기 -- 2024-01-15 추가
            , ISNULL(a.위촉제한_제재이력, 'N') AS 위촉제한_제재이력 -- 2025.02.19 추가
            , ISNULL(a.위촉제한_이클린미제공, 'N') AS 위촉제한_이클린미제공 -- 2025.02.19 추가

			, 1 AS 위촉서류첨부수
			
			,	CASE	WHEN	ISNULL(hu.소속지점협회코드,'')=''
						THEN	JM.협회지점번호
						ELSE	hu.소속지점협회코드
				END AS 협회지점번호
	 		,	CASE	WHEN	ISNULL(hu.소속지점협회코드,'')=''
						THEN	JM.협회신고명
						ELSE	HM.협회신고명
				END AS 협회신고명
			, a.등록사원코드         
			, a.등록일자             
			, a.수정사원코드         
			, a.수정일자             
			, hu.사업단
			, hu.본부, hu.지점,hu.센터,hu.팀  , isnull(hu.재직상세,'108') as 입사자_재직상세
			, hu.소속조직명
			, hu.재직구분
			, a.필수서류체크
			, hu.조직권한코드
			, hu.조직권한명
			, 재입사여부
			, ISNULL(d.위촉서류건수,0) AS 위촉서류건수
			
	   from 사원_후보자_영업사원 a (nolock)
	   left outer join 사원마스터v hu(nolock) on a.사원코드 = hu.사원코드
	   left outer join 사원마스터v b(nolock) on a.신청자_사원코드 = b.사원코드 
	   --left outer join 사원마스터v M(nolock) on (case when isnull(a.멘토_사원코드,'') ='' then hu.Mentor사번 else a.멘토_사원코드 end) = M.사원코드
	
	   left outer join 사원마스터v YM (nolock) on a.유치사원 = YM.사원코드
	   left outer join 사원마스터v SM (nolock) on a.사업단_승인자 = SM.사원코드
	   left outer join 사원마스터v BM (nolock) on a.본사_승인자 = BM.사원코드
	   
	   left outer join 점포마스터V JM (nolock) on hu.점포코드 = JM.점포코드
	   left outer join 점포마스터V HM (nolock) on hu.소속지점협회코드 = HM.협회지점번호
   
	  -- left outer join 사원_FP입보관리 G(nolock) on a.입사자_사원코드 = G.사원코드 -- and G.심사상태 ='S02' -- 보증보험, 승인건.
	    left outer join 사원_FP입보관리 G(nolock) on a.사원코드 = G.사원코드
			                                                 and G.가입방식 in ('B','C','G','O','P') -- 보증보험..
															 and G.일련번호 = ( select max(일련번호) from 사원_FP입보관리 where 사원코드 = G.사원코드 and 가입방식 in ('B','C','G','O','P') and 가입가능여부 = 'T')
			 
	   left outer join 사원_교육관리  G2(nolock) on a.사원코드 = G2.사원코드 
	              and G2.신청일자 = (select max(신청일자) from 사원_교육관리 where 사원코드 = a.사원코드)
		
		LEFT OUTER JOIN #사원_위촉서류건수 d on a.사원코드 = d.사원코드 
	  where a.일련번호 = @일련번호


	  group by 
	  a.일련번호             
			, a.신청일자             
			, a.신청자_사원코드 
			, a.본사_진행상태
			, a.사업단_진행상태           
			, a.사업단_승인완료일	
			, a.사업단_승인자		
			, a.사업단_미승인사유
			, SM.사원명				
			, SM.소속조직명			
		    , a.입사일자
			, a.본사_승인완료일		
			, a.본사_승인자			
			, BM.사원명				
			, BM.소속조직명			
			, a.본사_미승인사유

			, a.직상점포         
			, a.성명                 
			, a.사원코드             
			, a.주민번호앞           
			, a.주민번호뒤           
			, a.증명사진_파일명      
			, a.증명사진_파일경로    
			, a.영문명               
			, a.직급코드             
			, a.직책코드             
			, a.권한코드             
			, a.우편번호             
			, a.주소                 
			, a.주소상세             
			, a.휴대폰1              
			, a.휴대폰2              
			, a.휴대폰3              
			, a.이메일               
			, a.소득구분             
			, a.유치사원
			, YM.사원명
			, YM.소속조직명 
			, a.실제생일             
			, a.생일음양             
			, a.생보협회_신청여부    
			, a.생보협회_자격        
			, a.생보협회_경력여부
			, a.협회_고유번호
			, a.생보협회_등록일자
			, a.생보협회_보험사    
			, a.손보협회_신청여부    
			, a.손보협회_자격        
			, a.손보협회_경력여부
			, a.손보협회_등록일자  
			, a.손보협회_보험사
			, a.변액_자격유무        
			, a.변액_자격취득일      
			, a.변액_자격번호        
			, a.변액_자격증종류      
			, a.내외국인             
			, a.국적                 
			, a.체류정보             
			, a.개명여부             
			, a.개명전이름           
			, a.상벌사항_유무
			, a.상벌사항_제재사항   
			, a.상벌사항_제재일자  
			, a.상벌사항_사고시작일 
			, a.상벌사항_사고종료일 
			, a.상벌사항_사고사항	         
			, a.계좌_관계            
			, a.계좌_은행코드        
			, a.계좌_예금주          
			, a.계좌_계좌번호        
			, a.계좌_비고   
			
			-- 후보자 심사 상세화
			, a.서울보증보험_신청여부
			, a.서울보증보험_가입금액
			, a.서울보증보험_동의여부
			, a.서울보증보험_결과    
			, a.산재보험             
			, a.산재보험_미신청사유  
			, a.산재보험_적용제외

			, a.위촉제한_신용리스크
			, a.위촉제한_보증보험   
			, a.위촉제한_보험법위반  
			, a.위촉제한_이적횟수초과
            , a.위촉제한_제재이력     -- 2025.02.19 추가
            , a.위촉제한_이클린미제공 -- 2025.02.19 추가
			, a.위촉제한_여부 -- 2023-09-07 추가
			-- 위촉제한_상벌사항 

			, a.위촉제한_보험사기 -- 2024-01-15 추가

			, JM.협회지점번호
			, JM.협회신고명
			,	hu.소속지점협회코드
	 		,	HM.협회신고명
			, a.등록사원코드         
			, a.등록일자             
			, a.수정사원코드         
			, a.수정일자             
			, hu.사업단
			, hu.본부, hu.지점,hu.센터,hu.팀,hu.재직상세
			, hu.소속조직명
			, hu.재직구분
			, a.필수서류체크
			, hu.조직권한코드
			, hu.조직권한명
			, d.위촉서류건수 
			, a.재입사여부

	  
end 