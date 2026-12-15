// 创建节点（类似表中的行）
CREATE (u:User {
  userId: '1000',
  username: 'johndoe',
  age: 30,
  height: 175.5,
  isActive: true,
  registrationDate: date('2023-01-01'),
  skills: ['Java', 'Python', 'SQL'],
  metadata: 'Some metadata',
  coordinates: point({longitude: -73.97, latitude: 40.77})
})

// 创建关系
MATCH (u:User {userId: '1000'})
CREATE (u)-[:FRIENDS_WITH {
  since: date('2010-05-15'),
  closeness: 0.8
}]->(:User {
  userId: '1001',
  username: 'alice',
  age: 28
})

// 创建索引
CREATE INDEX FOR (u:User) ON (u.userId)
CREATE INDEX FOR (u:User) ON (u.username)
CREATE INDEX FOR ()-[r:FRIENDS_WITH]-() ON (r.since)

    // 创建全文索引
CREATE FULLTEXT INDEX userSearch FOR (u:User) ON EACH [u.username, u.skills]

// 创建约束（类似主键）
CREATE CONSTRAINT unique_user_id FOR (u:User) REQUIRE u.userId IS UNIQUE