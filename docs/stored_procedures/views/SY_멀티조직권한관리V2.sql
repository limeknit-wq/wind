
CREATE view [dbo].[SY_멀티조직권한관리V2]
as
  -- 사업단레벨 멀티권한자.
 select   hu.사원명, g1.권한명,hu.조직권한코드,s1.사업단명, s1.본부명, s1.지점명, s1.센터명, s1.팀명, s1.순서3
		  , a.일련번호
		  , a.사원코드
		  , a.조직권한구분
		  , a.직책구분
		  , a.사업단
		  , a.본부
		  , a.지점 
		  , a.센터
		  , a.팀 
		  , a.시작년월
		  , a.종료년월 
  from SY_멀티조직권한관리 a
 inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
 left outer join sy_권한관리 g1 on a.직책구분 = g1.권한코드 
 left outer join 점포마스터v s1 on a.사업단 = s1.점포코드    -- 지점기준으로 멀티권한 부여되게...
 where convert(varchar(6),getdate(),112) between a.시작년월 and a.종료년월 
   and a.조직권한구분 ='01'   -- 사업단레벨

 union all
  -- 본부레벨 멀티권한자.
 select   hu.사원명, g1.권한명,hu.조직권한코드,s1.사업단명, s1.본부명, s1.지점명, s1.센터명, s1.팀명, s1.순서3
		  , a.일련번호
		  , a.사원코드
		  , a.조직권한구분
		  , a.직책구분
		  , a.사업단
		  , a.본부
		  , a.지점 
		  , a.센터
		  , a.팀 
		  , a.시작년월
		  , a.종료년월 
  from SY_멀티조직권한관리 a
 inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
 left outer join sy_권한관리 g1 on a.직책구분 = g1.권한코드 
 left outer join 점포마스터v s1 on a.본부 = s1.점포코드    -- 지점기준으로 멀티권한 부여되게...
 where convert(varchar(6),getdate(),112) between a.시작년월 and a.종료년월 
   and a.조직권한구분 ='02'   -- 본부레벨

 union all
  -- 지점레벨 멀티권한자
  select   hu.사원명, g1.권한명,hu.조직권한코드,s1.사업단명, s1.본부명, s1.지점명, s1.센터명, s1.팀명, s1.순서3
		  , a.일련번호
		  , a.사원코드
		  , a.조직권한구분
		  , a.직책구분
		  , a.사업단
		  , a.본부
		  , a.지점 
		  , a.센터
		  , a.팀 
		  , a.시작년월
		  , a.종료년월 
  from SY_멀티조직권한관리 a
 inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
 left outer join sy_권한관리 g1 on a.직책구분 = g1.권한코드 
 left outer join 점포마스터v s1 on a.지점 = s1.점포코드    -- 지점기준으로 멀티권한 부여되게...
 where convert(varchar(6),getdate(),112) between a.시작년월 and a.종료년월 
   and a.조직권한구분 ='04'   -- 지점레벨

    union all
  -- 센터레벨 멀티권한자
  select   hu.사원명, g1.권한명,hu.조직권한코드,s1.사업단명, s1.본부명, s1.지점명, s1.센터명, s1.팀명, s1.순서3
		  , a.일련번호
		  , a.사원코드
		  , a.조직권한구분
		  , a.직책구분
		  , a.사업단
		  , a.본부
		  , a.지점 
		  , a.센터
		  , a.팀 
		  , a.시작년월
		  , a.종료년월 
  from SY_멀티조직권한관리 a
 inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
 left outer join sy_권한관리 g1 on a.직책구분 = g1.권한코드 
 left outer join 점포마스터v s1 on a.센터 = s1.점포코드    -- 지점기준으로 멀티권한 부여되게...
 where convert(varchar(6),getdate(),112) between a.시작년월 and a.종료년월 
   and a.조직권한구분 ='05'   -- 센터레벨

     union all
  -- 팀레벨 멀티권한자
  select   hu.사원명, g1.권한명,hu.조직권한코드,s1.사업단명, s1.본부명, s1.지점명, s1.센터명, s1.팀명, s1.순서3
		  , a.일련번호
		  , a.사원코드
		  , a.조직권한구분
		  , a.직책구분
		  , a.사업단
		  , a.본부
		  , a.지점 
		  , a.센터
		  , a.팀 
		  , a.시작년월
		  , a.종료년월 
  from SY_멀티조직권한관리 a
 inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
 left outer join sy_권한관리 g1 on a.직책구분 = g1.권한코드 
 left outer join 점포마스터v s1 on a.팀 = s1.점포코드    -- 지점기준으로 멀티권한 부여되게...
 where convert(varchar(6),getdate(),112) between a.시작년월 and a.종료년월 
   and a.조직권한구분 ='06'   -- 팀레벨

