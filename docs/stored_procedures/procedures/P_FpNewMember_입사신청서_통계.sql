/*
DESC : 입사신청서 통계 
  신청, 승인, 미결, 보완완료, 거절 
  => 통계
SELECT * FROM 사원_후보자_영업사원 where 직상점포 = '0000000011'
exec P_FpNewMember_입사신청서_통계 '20200601','20200618','0000000011','A'
*/

CREATE proc [dbo].[P_FpNewMember_입사신청서_통계]  
@조회시작일        varchar(8) = '',
@조회종료일        varchar(8) = '',
@직상점포			varchar(10) ='',
@조회일자구분      varchar(10) ='' ,
@화면구분	      varchar(20) ='' ,
@사업단_진행상태  varchar(20) ='' ,
@본사_진행상태  varchar(20) ='' 
as
 set nocount on;

 set @직상점포 = isnull(@직상점포,'0000000000')  
	IF @화면구분 ='후보자승인'
	bEGIN
	  select   sum(case when ISNULL(본사_진행상태,'') ='' AND 사업단_진행상태='02' then 1 else 0 end) as 신청 
			 , sum(case when 본사_진행상태 ='02' then 1 else 0 end) as 본사승인
			 , sum(case when 본사_진행상태 ='01' then 1 else 0 end) as 본사반려 
	--		 , sum(case when 본사_진행상태 ='04' then 1 else 0 end) as 보완완료
	--		 , sum(case when 본사_진행상태 ='05' then 1 else 0 end) as 거절
	   from 사원_후보자_영업사원 a(nolock) 
	   inner join
				F_ORG_TopDown(@직상점포) d
		on		a.직상점포 = d.점포코드
	   where (CASE WHEN @조회일자구분 = 'A' THEN (case when isnull(a.생보협회_등록일자,'99991231') > isnull(a.손보협회_등록일자,'99991231') then a.손보협회_등록일자 
					when isnull(a.생보협회_등록일자,'99991231')  <=  isnull(a.손보협회_등록일자,'99991231') then a.생보협회_등록일자 end)
					WHEN @조회일자구분 = 'B' THEN a.신청일자
					END		   
		) 		   BETWEEN @조회시작일 AND @조회종료일
  END

  IF @화면구분 = '후보자등록'
	bEGIN
	  select   sum(case when ISNULL(본사_진행상태,'') ='' AND 사업단_진행상태='01' then 1 else 0 end) as 신청 
			 , sum(case when 본사_진행상태 ='02' then 1 else 0 end) as 본사승인
			 , sum(case when 사업단_진행상태 ='02' then 1 else 0 end) as 사업단승인
	--		 , sum(case when 본사_진행상태 ='04' then 1 else 0 end) as 보완완료
	--		 , sum(case when 본사_진행상태 ='05' then 1 else 0 end) as 거절
	   from 사원_후보자_영업사원 a(nolock) 
	   inner join 사원마스터v b(nolock) on a.사원코드 = b.사원코드
	   inner join
				F_ORG_TopDown(@직상점포) d
		on		a.직상점포 = d.점포코드
	   where  a.신청일자 BETWEEN @조회시작일 AND @조회종료일
		and	 a.사업단_진행상태 like @사업단_진행상태 + '%'
		and a.본사_진행상태 like @본사_진행상태 + '%'
  END