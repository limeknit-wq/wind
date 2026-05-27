



CREATE view [dbo].[점포_직무담당사업단v] as 
select b.사원명,  b.직상점포코드
		, isnull(b.사업단,'')		사업단
		, isnull(b.사업단명,'')		사업단명
		, isnull(b.본부,'')			본부
		, isnull(b.본부명,'')		본부명
		, isnull(b.단축본부명,'')   단축본부명
		, isnull(b.지점,'')			지점
		, isnull(b.지점명,'')		지점명
		, isnull(b.센터,'')			센터
		, isnull(b.센터명,'')		센터명
		, isnull(b.팀,'')			팀
		, isnull(b.팀명,'')			팀명
		, isnull(b.재직구분명,'')   재직구분명
		, a.*
  from 점포_직무담당사업단 a
  inner join 사원마스터v b on a.담당사원코드 = b.사원코드 
