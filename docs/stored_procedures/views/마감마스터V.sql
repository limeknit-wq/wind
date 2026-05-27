

create view 마감마스터V as

select 업적년월,인사마감,계약마감,예외처리마감,
       case when (isnull(수입수수료오픈일,'')='' or 수입수수료오픈일 > convert(varchar(8),getdate(),112)) then 'F' else 'T' end as 수입수수료오픈여부,
	   case when (isnull(급여조직오픈일,'')='' or 급여조직오픈일 > convert(varchar(8),getdate(),112)) then 'F' else 'T' end as 급여조직오픈여부,
	   case when (isnull(급여개인오픈일,'')='' or 급여개인오픈일 > convert(varchar(8),getdate(),112)) then 'F' else 'T' end as 급여개인오픈여부, 
       수입수수료오픈일,급여조직오픈일,급여개인오픈일,
	   예외처리마감_지급,지사분담금마감,비고,
	   등록사원코드,수정사원코드, 등록일자,수정일자 
 from 마감마스터

  