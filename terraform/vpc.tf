# 1. Passerelle Internet (Internet Gateway)
# Permet au bastion de communiquer avec l'extérieur
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# 2. Sous-réseau Public
# Accueillera le Bastion Host (seul point d'entrée SSH sécurisé)
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true # Donne une IP publique
  availability_zone       = "${var.region}a"

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

# 3. Sous-réseau Privé
# Accueillera l'application et Jenkins (Inaccessible d'Internet)
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.region}a"

  tags = {
    Name = "${var.project_name}-private-subnet"
  }
}

# 4. Table de routage pour le sous-réseau Public
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

# 5. Association de la table de routage au sous-réseau public
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public_rt.id
}
# 1. Créer une IP élastique pour la NAT Gateway
resource "aws_eip" "nat" {
  domain = "vpc"
}

# 2. Créer la NAT Gateway dans le sous-réseau PUBLIC
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public.id # Très important : doit être dans le PUBLIC

  tags = { Name = "${var.project_name}-nat" }
}

# 3. Créer une table de routage pour le sous-réseau PRIVÉ
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = { Name = "${var.project_name}-private-rt" }
}

# 4. Associer cette table au sous-réseau PRIVÉ
resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private_rt.id
}
