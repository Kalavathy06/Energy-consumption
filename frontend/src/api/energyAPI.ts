import axios from "axios";

const API = "http://localhost:8000";

export const uploadFile = (file: File) => {
  const formData = new FormData();
  formData.append("file", file);

  return axios.post(`${API}/upload`, formData);
};

export const getDashboard = () => {
  return axios.get(`${API}/dashboard`);
};

export const getAlerts = () => {
  return axios.get(`${API}/alerts`);
};