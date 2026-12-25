import { useCallback, useEffect, useMemo, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import {
  Form,
  Input,
  InputNumber,
  Select,
  Button,
  Upload,
  Typography,
  Space,
  Divider,
  Table,
  Popconfirm,
  message,
  Spin,
} from "antd";
import {
  ArrowLeftOutlined,
  UploadOutlined,
  DeleteOutlined,
} from "@ant-design/icons";
import { formatApiError, storeApi } from "../api/client";

const { Title } = Typography;
const { TextArea } = Input;

const AGE_RATINGS = [
  { label: "0+", value: 0 },
  { label: "6+", value: 6 },
  { label: "8+", value: 8 },
  { label: "12+", value: 12 },
  { label: "16+", value: 16 },
  { label: "18+", value: 18 },
];

const ARCHITECTURES = [
  { label: "arm64-v8a", value: "arm64-v8a" },
  { label: "armeabi-v7a", value: "armeabi-v7a" },
  { label: "x86_64", value: "x86_64" },
  { label: "universal", value: "universal" },
];

const STATIC_BUILD_COLUMNS = [
  { title: "Версия", dataIndex: "version_name", key: "version_name" },
  { title: "Код", dataIndex: "version_code", key: "version_code" },
  { title: "Архитектура", dataIndex: "architecture", key: "architecture" },
  { title: "Файл", dataIndex: "filename", key: "filename" },
];

export default function AppFormPage() {
  const { id } = useParams();
  const isEdit = Boolean(id);
  const navigate = useNavigate();
  const [form] = Form.useForm();

  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(false);
  const [submitting, setSubmitting] = useState(false);

  const [iconFile, setIconFile] = useState([]);
  const [screenshotFiles, setScreenshotFiles] = useState([]);
  const [existingScreenshots, setExistingScreenshots] = useState([]);
  const [mediaVersion, setMediaVersion] = useState(() => Date.now());

  const [builds, setBuilds] = useState([]);
  const [apkFile, setApkFile] = useState([]);
  const [versionName, setVersionName] = useState("1.0.0");
  const [versionCode, setVersionCode] = useState(1);
  const [architecture, setArchitecture] = useState("arm64-v8a");

  const loadExistingMedia = useCallback(async (appId) => {
    try {
      const [screensRes, buildsRes] = await Promise.all([
        storeApi.getScreenshots(appId),
        storeApi.getBuilds(appId),
      ]);
      setExistingScreenshots(screensRes.data);
      setBuilds(buildsRes.data.items);
      setMediaVersion(Date.now());
    } catch {
      message.error("Не удалось загрузить медиафайлы и сборки");
    }
  }, []);

  const handleDeleteExistingScreenshot = useCallback(
    async (index) => {
      try {
        await storeApi.deleteScreenshot(id, index);
        message.success("Скриншот удалён");
        await loadExistingMedia(id);
      } catch {
        message.error("Не удалось удалить скриншот");
      }
    },
    [id, loadExistingMedia],
  );

  const handleDeleteBuild = useCallback(async (buildId) => {
    try {
      await storeApi.deleteBuild(buildId);
      message.success("Сборка удалена");
      setBuilds((prev) => prev.filter((b) => b.id !== buildId));
    } catch {
      message.error("Не удалось удалить сборку");
    }
  }, []);

  const onFinish = useCallback(
    async (values) => {
      if (apkFile.length > 0 && (!versionName.trim() || versionCode == null)) {
        message.error("Укажите версию и код сборки для APK");
        return;
      }

      setSubmitting(true);
      try {
        let targetAppId = id;

        if (isEdit) {
          const updatePayload = { ...values };
          delete updatePayload.package_name;
          await storeApi.updateApp(id, updatePayload);
        } else {
          const res = await storeApi.createApp(values);
          targetAppId = res.data.id;
        }

        if (iconFile.length > 0) {
          await storeApi.uploadIcon(targetAppId, iconFile[0]);
        }

        for (const file of screenshotFiles) {
          await storeApi.uploadScreenshot(targetAppId, file);
        }

        if (apkFile.length > 0) {
          await storeApi.uploadBuild(targetAppId, {
            version_name: versionName.trim(),
            version_code: versionCode,
            architecture,
            file: apkFile[0],
          });
        }

        message.success(
          isEdit ? "Изменения сохранены" : "Приложение опубликовано",
        );
        navigate("/apps");
      } catch (error) {
        message.error(formatApiError(error, "Ошибка при сохранении"));
      } finally {
        setSubmitting(false);
      }
    },
    [
      id,
      isEdit,
      iconFile,
      screenshotFiles,
      apkFile,
      versionName,
      versionCode,
      architecture,
      navigate,
    ],
  );

  const buildColumns = useMemo(
    () => [
      ...STATIC_BUILD_COLUMNS,
      {
        title: "Действия",
        key: "actions",
        render: (_, record) => (
          <Popconfirm
            title="Удалить сборку?"
            onConfirm={() => handleDeleteBuild(record.id)}
          >
            <Button danger size="small" icon={<DeleteOutlined />} />
          </Popconfirm>
        ),
      },
    ],
    [handleDeleteBuild],
  );

  useEffect(() => {
    const loadData = async () => {
      setLoading(true);
      try {
        const catRes = await storeApi.getCategories();
        setCategories(catRes.data);

        if (isEdit) {
          const appRes = await storeApi.getAppById(id);
          const data = appRes.data;
          form.setFieldsValue({
            name: data.name,
            developer: data.developer,
            description_short: data.description_short,
            description_full: data.description_full,
            age_rating: data.age_rating,
            category_id: data.category_id,
            package_name: data.package_name,
          });
          await loadExistingMedia(id);
        }
      } catch {
        message.error("Ошибка при загрузке данных");
      } finally {
        setLoading(false);
      }
    };

    loadData();
  }, [id, isEdit, form, loadExistingMedia]);

  if (loading) {
    return (
      <Spin size="large" style={{ display: "block", margin: "60px auto" }} />
    );
  }

  return (
    <div style={{ maxWidth: 760 }}>
      <Space style={{ marginBottom: 20 }}>
        <Button icon={<ArrowLeftOutlined />} onClick={() => navigate("/apps")}>
          Назад
        </Button>
        <Title level={3} style={{ margin: 0 }}>
          {isEdit ? "Редактирование приложения" : "Новое приложение"}
        </Title>
      </Space>

      <Form form={form} layout="vertical" onFinish={onFinish}>
        <Form.Item
          name="name"
          label="Название приложения"
          rules={[{ required: true, message: "Введите название" }]}
        >
          <Input placeholder="Например: Itmo Market" />
        </Form.Item>

        <Form.Item
          name="developer"
          label="Компания-разработчик"
          rules={[{ required: true, message: "Введите разработчика" }]}
        >
          <Input placeholder="Например: ITMO" />
        </Form.Item>

        <Space size="large" style={{ display: "flex" }}>
          <Form.Item
            name="category_id"
            label="Категория"
            rules={[{ required: true, message: "Выберите категорию" }]}
            style={{ width: 240 }}
          >
            <Select
              placeholder="Выберите категорию"
              options={categories.map((c) => ({ label: c.name, value: c.id }))}
            />
          </Form.Item>

          <Form.Item
            name="age_rating"
            label="Возрастной рейтинг"
            rules={[{ required: true, message: "Укажите рейтинг" }]}
            style={{ width: 180 }}
          >
            <Select placeholder="Рейтинг" options={AGE_RATINGS} />
          </Form.Item>
        </Space>

        <Form.Item
          name="package_name"
          label="Package Name"
          rules={[{ required: true, message: "Введите имя пакета" }]}
        >
          <Input placeholder="ru.itmo.market" disabled={isEdit} />
        </Form.Item>

        <Form.Item
          name="description_short"
          label="Краткое описание"
          rules={[{ required: true, message: "Введите краткое описание" }]}
        >
          <Input maxLength={512} showCount />
        </Form.Item>

        <Form.Item
          name="description_full"
          label="Полное описание"
          rules={[{ required: true, message: "Введите полное описание" }]}
        >
          <TextArea rows={5} />
        </Form.Item>

        <Divider orientation="left">Иконка и скриншоты (только PNG)</Divider>

        <Form.Item label="Иконка (PNG)">
          <Upload
            accept="image/png"
            maxCount={1}
            fileList={iconFile}
            beforeUpload={(file) => {
              setIconFile([file]);
              return false;
            }}
            onRemove={() => setIconFile([])}
          >
            <Button icon={<UploadOutlined />}>Выбрать icon.png</Button>
          </Upload>
        </Form.Item>

        {isEdit && existingScreenshots.length > 0 && (
          <Form.Item label="Загруженные скриншоты">
            <Space wrap>
              {existingScreenshots.map((url, idx) => (
                <div
                  key={url}
                  style={{
                    position: "relative",
                    border: "1px solid #d9d9d9",
                    padding: 4,
                    borderRadius: 4,
                  }}
                >
                  <img
                    src={`${storeApi.resolveAssetUrl(url)}?t=${mediaVersion}`}
                    alt=""
                    style={{ height: 100, display: "block" }}
                  />
                  <Button
                    danger
                    size="small"
                    icon={<DeleteOutlined />}
                    style={{ marginTop: 4, width: "100%" }}
                    onClick={() => handleDeleteExistingScreenshot(idx)}
                  >
                    Удалить
                  </Button>
                </div>
              ))}
            </Space>
          </Form.Item>
        )}

        <Form.Item label="Добавить новые скриншоты (PNG)">
          <Upload
            accept="image/png"
            multiple
            fileList={screenshotFiles}
            beforeUpload={(file) => {
              setScreenshotFiles((prev) => [...prev, file]);
              return false;
            }}
            onRemove={(file) => {
              setScreenshotFiles((prev) =>
                prev.filter((f) => f.uid !== file.uid),
              );
            }}
          >
            <Button icon={<UploadOutlined />}>Выбрать скриншоты</Button>
          </Upload>
        </Form.Item>

        <Divider orientation="left">Сборки (APK)</Divider>

        {isEdit && builds.length > 0 && (
          <Table
            rowKey="id"
            columns={buildColumns}
            dataSource={builds}
            pagination={false}
            size="small"
            style={{ marginBottom: 16 }}
          />
        )}

        <Space wrap style={{ marginBottom: 16 }}>
          <Input
            placeholder="Версия (1.0.0)"
            value={versionName}
            onChange={(e) => setVersionName(e.target.value)}
            style={{ width: 140 }}
          />
          <InputNumber
            min={1}
            placeholder="Код (1)"
            value={versionCode}
            onChange={(val) => setVersionCode(val)}
            style={{ width: 110 }}
          />
          <Select
            value={architecture}
            onChange={(val) => setArchitecture(val)}
            options={ARCHITECTURES}
            style={{ width: 150 }}
          />
          <Upload
            accept=".apk"
            maxCount={1}
            fileList={apkFile}
            beforeUpload={(file) => {
              setApkFile([file]);
              return false;
            }}
            onRemove={() => setApkFile([])}
          >
            <Button icon={<UploadOutlined />}>Выбрать .apk</Button>
          </Upload>
        </Space>

        <Form.Item>
          <Button
            type="primary"
            htmlType="submit"
            loading={submitting}
            size="large"
          >
            {isEdit ? "Сохранить изменения" : "Опубликовать приложение"}
          </Button>
        </Form.Item>
      </Form>
    </div>
  );
}
