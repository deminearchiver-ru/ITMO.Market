import { useCallback, useEffect, useMemo, useState } from "react";
import { useNavigate } from "react-router-dom";
import {
  Table,
  Button,
  Space,
  Input,
  Select,
  Popconfirm,
  Tag,
  Avatar,
  Typography,
  message,
} from "antd";
import {
  PlusOutlined,
  EditOutlined,
  DeleteOutlined,
  SearchOutlined,
} from "@ant-design/icons";

import { storeApi } from "../api/client";

const { Title } = Typography;

export default function AppsListPage() {
  const [apps, setApps] = useState([]);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(false);
  const [search, setSearch] = useState("");
  const [selectedCategory, setSelectedCategory] = useState(null);
  const navigate = useNavigate();

  const fetchCategories = useCallback(async () => {
    try {
      const response = await storeApi.getCategories();
      setCategories(response.data);
    } catch {
      message.error("Не удалось загрузить категории");
    }
  }, []);

  const fetchApps = useCallback(async () => {
    setLoading(true);
    try {
      const params = {};
      if (search) params.search = search;
      if (selectedCategory) params.category = selectedCategory;
      const response = await storeApi.getApps(params);
      setApps(response.data.items);
    } catch {
      message.error("Не удалось загрузить список приложений");
    } finally {
      setLoading(false);
    }
  }, [search, selectedCategory]);

  const handleDelete = useCallback(async (id) => {
    try {
      await storeApi.deleteApp(id);
      message.success("Приложение удалено");
      setApps((prev) => prev.filter((item) => item.id !== id));
    } catch {
      message.error("Ошибка при удалении");
    }
  }, []);

  const getCategoryName = useCallback(
    (categoryId) => {
      const found = categories.find((c) => c.id === categoryId);
      return found ? found.name : categoryId;
    },
    [categories],
  );

  useEffect(() => {
    fetchCategories();
  }, [fetchCategories]);

  useEffect(() => {
    fetchApps();
  }, [fetchApps]);

  const columns = [
    {
      title: "Иконка",
      dataIndex: "id",
      key: "icon",
      width: 80,
      render: (id, record) => (
        <Avatar
          shape="square"
          size={48}
          src={`${storeApi.getIconUrl(id)}?t=${Date.now()}`}
        >
          {record.name[0]}
        </Avatar>
      ),
    },
    {
      title: "Название",
      dataIndex: "name",
      key: "name",
      render: (text, record) => (
        <div>
          <strong>{text}</strong>
          <div style={{ fontSize: 12, color: "#888" }}>
            {record.package_name}
          </div>
        </div>
      ),
    },
    {
      title: "Разработчик",
      dataIndex: "developer",
      key: "developer",
    },
    {
      title: "Категория",
      dataIndex: "category_id",
      key: "category_id",
      render: (categoryId) => (
        <Tag color="blue">{getCategoryName(categoryId)}</Tag>
      ),
    },
    {
      title: "Возраст",
      dataIndex: "age_rating",
      key: "age_rating",
      width: 90,
      render: (age) => `${age}+`,
    },
    {
      title: "Действия",
      key: "actions",
      width: 130,
      render: (_, record) => (
        <Space>
          <Button
            icon={<EditOutlined />}
            onClick={() => navigate(`/apps/${record.id}/edit`)}
          />
          <Popconfirm
            title="Удалить приложение?"
            onConfirm={() => handleDelete(record.id)}
            okText="Да"
            cancelText="Нет"
          >
            <Button danger icon={<DeleteOutlined />} />
          </Popconfirm>
        </Space>
      ),
    },
  ];

  return (
    <div>
      <div
        style={{
          display: "flex",
          justifyContent: "space-between",
          alignItems: "center",
          marginBottom: 20,
        }}
      >
        <Title level={3} style={{ margin: 0 }}>
          Каталог приложений
        </Title>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => navigate("/apps/new")}
        >
          Добавить приложение
        </Button>
      </div>

      <Space style={{ marginBottom: 16 }}>
        <Input
          placeholder="Поиск по названию..."
          prefix={<SearchOutlined />}
          allowClear
          style={{ width: 260 }}
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />
        <Select
          placeholder="Все категории"
          allowClear
          style={{ width: 200 }}
          value={selectedCategory}
          onChange={(value) => setSelectedCategory(value)}
          options={categories.map((cat) => ({
            label: cat.name,
            value: cat.slug,
          }))}
        />
      </Space>

      <Table
        rowKey="id"
        columns={columns}
        dataSource={apps}
        loading={loading}
        pagination={{ pageSize: 10 }}
      />
    </div>
  );
}
